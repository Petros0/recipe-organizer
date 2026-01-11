package handler

import (
	"errors"
	"fmt"
	"strings"
	"time"

	supadata "github.com/petros0/supadata-go"
)

// ErrNotSocialMediaURL indicates the URL is not from a supported social media platform
var ErrNotSocialMediaURL = errors.New("URL is not from a supported social media platform")

// ErrNotARecipe indicates the content does not appear to be a recipe
var ErrNotARecipe = errors.New("content does not appear to be a recipe")

// ErrLowConfidence indicates the recipe detection confidence is below threshold
var ErrLowConfidence = errors.New("recipe detection confidence below threshold")

// RecipeConfidenceThreshold is the minimum confidence required to proceed with transcript extraction
const RecipeConfidenceThreshold = 0.9

// SocialMediaStrategy implements FetchStrategy for social media platforms
// using Supadata for metadata/transcript and Gemini for recipe extraction
type SocialMediaStrategy struct {
	supadataClient *supadata.Supadata
	geminiClient   *GeminiClient
	logger         *Logger
}

// NewSocialMediaStrategy creates a new SocialMediaStrategy
func NewSocialMediaStrategy(logger *Logger) *SocialMediaStrategy {
	return &SocialMediaStrategy{
		supadataClient: supadata.NewSupadata(
			supadata.WithTimeout(60 * time.Second),
		),
		geminiClient: NewGeminiClient(logger),
		logger:       logger,
	}
}

// Name returns the strategy name for logging
func (s *SocialMediaStrategy) Name() string {
	return "SocialMedia"
}

// CanHandle returns true if the URL is from a supported social media platform
func (s *SocialMediaStrategy) CanHandle(url string) bool {
	return isSocialMediaURL(url)
}

// ShouldCallNext returns true if the error indicates we should try the next strategy
func (s *SocialMediaStrategy) ShouldCallNext(err error) bool {
	// If it's not a social media URL, let other strategies handle it
	if errors.Is(err, ErrNotSocialMediaURL) {
		return true
	}
	// For other errors (API failures, no recipe found), don't retry with other strategies
	// since they won't be able to handle social media URLs either
	return false
}

// Fetch implements the three-phase recipe extraction:
// 1. Fetch metadata from Supadata
// 2. Use Gemini to detect recipe and extract from description if complete
// 3. If recipe detected (confidence >= 0.9) but incomplete, fetch transcript and extract
func (s *SocialMediaStrategy) Fetch(url string) (*Recipe, error) {
	if !s.CanHandle(url) {
		return nil, ErrNotSocialMediaURL
	}

	s.logInfo("Starting social media recipe extraction", map[string]interface{}{
		"url": url,
	})

	// Phase 1: Fetch metadata
	s.logInfo("Phase 1: Fetching metadata from Supadata")
	metadata, err := s.supadataClient.Metadata(url)
	if err != nil {
		s.logError("Failed to fetch metadata", map[string]interface{}{
			"error": err.Error(),
		})
		return nil, fmt.Errorf("failed to fetch metadata: %w", err)
	}

	s.logInfo("Metadata fetched successfully", map[string]interface{}{
		"title":       metadata.Title,
		"description": truncateString(metadata.Description, 100),
		"duration":    metadata.Media.Duration,
	})

	// Phase 2: Gemini detection and extraction from metadata
	s.logInfo("Phase 2: Detecting recipe with Gemini")
	detection, err := s.geminiClient.DetectAndExtractRecipe(
		metadata.Title,
		metadata.Description,
		metadata.Author.DisplayName,
		metadata.Tags,
	)
	if err != nil {
		s.logError("Failed to detect recipe", map[string]interface{}{
			"error": err.Error(),
		})
		return nil, fmt.Errorf("failed to detect recipe: %w", err)
	}

	// Check if it's a recipe at all
	if !detection.IsRecipe {
		s.logInfo("Content is not a recipe", map[string]interface{}{
			"confidence": detection.Confidence,
		})
		return nil, ErrNotARecipe
	}

	// If we found a complete recipe in the description, return it
	if detection.HasCompleteRecipe && detection.Recipe != nil {
		s.logInfo("Complete recipe found in metadata description")
		// Enrich with metadata
		if len(detection.Recipe.Image) == 0 && metadata.Media.ThumbnailUrl != "" {
			detection.Recipe.Image = []string{metadata.Media.ThumbnailUrl}
		}
		if detection.Recipe.Author == nil && metadata.Author.DisplayName != "" {
			detection.Recipe.Author = &Person{
				Type: "Person",
				Name: metadata.Author.DisplayName,
			}
		}
		return detection.Recipe, nil
	}

	// Check confidence threshold for transcript extraction
	if detection.Confidence < RecipeConfidenceThreshold {
		s.logInfo("Recipe confidence below threshold, skipping transcript", map[string]interface{}{
			"confidence": detection.Confidence,
			"threshold":  RecipeConfidenceThreshold,
		})
		return nil, fmt.Errorf("%w: confidence %.2f < %.2f", ErrLowConfidence, detection.Confidence, RecipeConfidenceThreshold)
	}

	// Phase 3: Fetch transcript and extract recipe
	s.logInfo("Phase 3: Fetching transcript from Supadata", map[string]interface{}{
		"confidence": detection.Confidence,
	})

	transcript, err := s.supadataClient.Transcript(&supadata.TranscriptParams{
		Url: url,
	})
	if err != nil {
		s.logError("Failed to fetch transcript", map[string]interface{}{
			"error": err.Error(),
		})
		return nil, fmt.Errorf("failed to fetch transcript: %w", err)
	}

	// Handle async transcript (job-based)
	var transcriptText string
	if transcript.IsAsync() {
		s.logInfo("Transcript is async, waiting for result", map[string]interface{}{
			"jobId": transcript.Async.JobId,
		})
		// Poll for result
		result, err := s.supadataClient.TranscriptResult(transcript.Async.JobId)
		if err != nil {
			s.logError("Failed to get transcript result", map[string]interface{}{
				"error": err.Error(),
			})
			return nil, fmt.Errorf("failed to get transcript result: %w", err)
		}
		transcriptText = combineTranscriptContent(result.Content)
	} else {
		transcriptText = combineTranscriptContent(transcript.Sync.Content)
	}

	if transcriptText == "" {
		s.logError("Empty transcript received")
		return nil, fmt.Errorf("empty transcript received")
	}

	s.logInfo("Transcript fetched successfully", map[string]interface{}{
		"length": len(transcriptText),
	})

	// Extract recipe from transcript
	recipe, err := s.geminiClient.ExtractRecipeFromTranscript(
		transcriptText,
		metadata.Title,
		metadata.Author.DisplayName,
		metadata.Media.ThumbnailUrl,
	)
	if err != nil {
		s.logError("Failed to extract recipe from transcript", map[string]interface{}{
			"error": err.Error(),
		})
		return nil, fmt.Errorf("failed to extract recipe from transcript: %w", err)
	}

	s.logInfo("Recipe extracted successfully from transcript", map[string]interface{}{
		"name":              recipe.Name,
		"ingredients_count": len(recipe.RecipeIngredient),
		"steps_count":       len(recipe.RecipeInstructions),
	})

	return recipe, nil
}

// isSocialMediaURL checks if the URL is from a supported social media platform
func isSocialMediaURL(url string) bool {
	lowerURL := strings.ToLower(url)
	return strings.Contains(lowerURL, "instagram.com") ||
		strings.Contains(lowerURL, "instagr.am") ||
		strings.Contains(lowerURL, "tiktok.com") ||
		strings.Contains(lowerURL, "vm.tiktok.com") ||
		strings.Contains(lowerURL, "youtube.com") ||
		strings.Contains(lowerURL, "youtu.be")
}

// combineTranscriptContent combines transcript segments into a single string
func combineTranscriptContent(content []supadata.TranscriptContent) string {
	var parts []string
	for _, segment := range content {
		if segment.Text != "" {
			parts = append(parts, segment.Text)
		}
	}
	return strings.Join(parts, " ")
}

// truncateString truncates a string to maxLen characters with ellipsis
func truncateString(s string, maxLen int) string {
	if len(s) <= maxLen {
		return s
	}
	return s[:maxLen-3] + "..."
}

func (s *SocialMediaStrategy) logInfo(msg string, fields ...map[string]interface{}) {
	if s.logger != nil {
		var f map[string]interface{}
		if len(fields) > 0 {
			f = fields[0]
		}
		s.logger.Info("social_media", msg, f)
	}
}

func (s *SocialMediaStrategy) logError(msg string, fields ...map[string]interface{}) {
	if s.logger != nil {
		var f map[string]interface{}
		if len(fields) > 0 {
			f = fields[0]
		}
		s.logger.Error("social_media", msg, f)
	}
}
