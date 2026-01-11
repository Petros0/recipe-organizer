package handler

import (
	"context"
	"encoding/json"
	"fmt"
	"os"

	"google.golang.org/genai"
)

// GeminiRecipe represents the simplified recipe structure returned by Gemini
type GeminiRecipe struct {
	Name               string   `json:"name"`
	Description        string   `json:"description,omitempty"`
	RecipeIngredient   []string `json:"recipeIngredient"`
	RecipeInstructions []string `json:"recipeInstructions"`
	PrepTime           string   `json:"prepTime,omitempty"`
	CookTime           string   `json:"cookTime,omitempty"`
	TotalTime          string   `json:"totalTime,omitempty"`
	RecipeYield        []string `json:"recipeYield,omitempty"`
	RecipeCategory     []string `json:"recipeCategory,omitempty"`
	RecipeCuisine      []string `json:"recipeCuisine,omitempty"`
	Image              []string `json:"image,omitempty"`
	Author             string   `json:"author,omitempty"`
}

// geminiDetectionResponse represents the raw response from Gemini for recipe detection
type geminiDetectionResponse struct {
	IsRecipe          bool          `json:"isRecipe"`
	Confidence        float64       `json:"confidence"`
	HasCompleteRecipe bool          `json:"hasCompleteRecipe"`
	Recipe            *GeminiRecipe `json:"recipe,omitempty"`
}

// RecipeDetectionResult represents Gemini's analysis of whether content contains a recipe
type RecipeDetectionResult struct {
	IsRecipe          bool    `json:"isRecipe"`
	Confidence        float64 `json:"confidence"`
	HasCompleteRecipe bool    `json:"hasCompleteRecipe"`
	Recipe            *Recipe `json:"recipe,omitempty"`
}

// convertGeminiRecipeToRecipe converts a GeminiRecipe to the standard Recipe format
func convertGeminiRecipeToRecipe(gr *GeminiRecipe) *Recipe {
	if gr == nil {
		return nil
	}

	recipe := &Recipe{
		Context:          "https://schema.org",
		Type:             "Recipe",
		Name:             gr.Name,
		RecipeIngredient: gr.RecipeIngredient,
		RecipeYield:      gr.RecipeYield,
		RecipeCategory:   gr.RecipeCategory,
		RecipeCuisine:    gr.RecipeCuisine,
		Image:            gr.Image,
	}

	if gr.Description != "" {
		recipe.Description = &gr.Description
	}
	if gr.PrepTime != "" {
		recipe.PrepTime = &gr.PrepTime
	}
	if gr.CookTime != "" {
		recipe.CookTime = &gr.CookTime
	}
	if gr.TotalTime != "" {
		recipe.TotalTime = &gr.TotalTime
	}
	if gr.Author != "" {
		recipe.Author = &Person{
			Type: "Person",
			Name: gr.Author,
		}
	}

	// Convert string instructions to RecipeInstruction objects
	for _, step := range gr.RecipeInstructions {
		recipe.RecipeInstructions = append(recipe.RecipeInstructions, RecipeInstruction{
			Type: "HowToStep",
			Text: step,
		})
	}

	return recipe
}

// GeminiClient wraps the Google Gemini API for recipe detection and extraction
type GeminiClient struct {
	apiKey string
	logger *Logger
}

// NewGeminiClient creates a new GeminiClient with the API key from environment
func NewGeminiClient(logger *Logger) *GeminiClient {
	return &GeminiClient{
		apiKey: os.Getenv("GEMINI_API_KEY"),
		logger: logger,
	}
}

// buildRecipeDetectionSchema returns the JSON schema for recipe detection
func buildRecipeDetectionSchema() map[string]any {
	return map[string]any{
		"type": "object",
		"properties": map[string]any{
			"isRecipe": map[string]any{
				"type":        "boolean",
				"description": "Whether the content is about cooking/making food",
			},
			"confidence": map[string]any{
				"type":        "number",
				"description": "Confidence score from 0.0 to 1.0 that this is a recipe",
			},
			"hasCompleteRecipe": map[string]any{
				"type":        "boolean",
				"description": "True only if description contains complete recipe with name, at least 2 ingredients, and at least 1 instruction step",
			},
			"recipe": map[string]any{
				"type":        "object",
				"description": "The extracted recipe, only populated if hasCompleteRecipe is true",
				"properties": map[string]any{
					"name": map[string]any{
						"type":        "string",
						"description": "The name/title of the recipe",
					},
					"description": map[string]any{
						"type":        "string",
						"description": "A brief description of the recipe",
					},
					"recipeIngredient": map[string]any{
						"type":        "array",
						"items":       map[string]any{"type": "string"},
						"description": "List of ingredients with quantities",
					},
					"recipeInstructions": map[string]any{
						"type":        "array",
						"items":       map[string]any{"type": "string"},
						"description": "Step-by-step cooking instructions",
					},
					"prepTime": map[string]any{
						"type":        "string",
						"description": "Preparation time in ISO 8601 duration format (e.g., PT15M)",
					},
					"cookTime": map[string]any{
						"type":        "string",
						"description": "Cooking time in ISO 8601 duration format (e.g., PT30M)",
					},
					"recipeYield": map[string]any{
						"type":        "array",
						"items":       map[string]any{"type": "string"},
						"description": "Number of servings or yield",
					},
				},
			},
		},
		"required": []string{"isRecipe", "confidence", "hasCompleteRecipe"},
	}
}

// buildGeminiRecipeExtractionSchema returns the JSON schema for recipe extraction from transcript
func buildGeminiRecipeExtractionSchema() map[string]any {
	return map[string]any{
		"type": "object",
		"properties": map[string]any{
			"name": map[string]any{
				"type":        "string",
				"description": "The name/title of the recipe",
			},
			"description": map[string]any{
				"type":        "string",
				"description": "A brief description of the dish",
			},
			"image": map[string]any{
				"type":        "array",
				"items":       map[string]any{"type": "string"},
				"description": "Image URLs for the recipe",
			},
			"author": map[string]any{
				"type":        "string",
				"description": "Author of the recipe",
			},
			"recipeIngredient": map[string]any{
				"type":        "array",
				"items":       map[string]any{"type": "string"},
				"description": "List of ingredients with quantities",
			},
			"recipeInstructions": map[string]any{
				"type":  "array",
				"items": map[string]any{"type": "string"},
				"description": "Step-by-step cooking instructions",
			},
			"prepTime": map[string]any{
				"type":        "string",
				"description": "Preparation time in ISO 8601 duration format",
			},
			"cookTime": map[string]any{
				"type":        "string",
				"description": "Cooking time in ISO 8601 duration format",
			},
			"totalTime": map[string]any{
				"type":        "string",
				"description": "Total time in ISO 8601 duration format",
			},
			"recipeYield": map[string]any{
				"type":        "array",
				"items":       map[string]any{"type": "string"},
				"description": "Number of servings or yield",
			},
			"recipeCategory": map[string]any{
				"type":        "array",
				"items":       map[string]any{"type": "string"},
				"description": "Category of the recipe (e.g., Dessert, Main Course)",
			},
			"recipeCuisine": map[string]any{
				"type":        "array",
				"items":       map[string]any{"type": "string"},
				"description": "Cuisine type (e.g., Italian, Mexican)",
			},
		},
		"required": []string{"name", "recipeIngredient", "recipeInstructions"},
	}
}

// DetectAndExtractRecipe analyzes metadata to detect if content is a recipe
// and extracts it if the description contains complete recipe information
func (c *GeminiClient) DetectAndExtractRecipe(title, description, author string, tags []string) (*RecipeDetectionResult, error) {
	if c.apiKey == "" {
		return nil, fmt.Errorf("GEMINI_API_KEY environment variable is not set")
	}

	ctx := context.Background()
	client, err := genai.NewClient(ctx, &genai.ClientConfig{
		APIKey:  c.apiKey,
		Backend: genai.BackendGeminiAPI,
	})
	if err != nil {
		return nil, fmt.Errorf("failed to create Gemini client: %w", err)
	}

	tagsStr := ""
	if len(tags) > 0 {
		tagsJSON, _ := json.Marshal(tags)
		tagsStr = string(tagsJSON)
	}

	prompt := fmt.Sprintf(`Analyze this social media content and determine if it contains a recipe.

Title: %s
Description: %s
Tags: %s
Author: %s

Rules:
- isRecipe: true if this content is about cooking/making food
- confidence: how confident you are (0.0-1.0) that this is a recipe
- hasCompleteRecipe: true ONLY if the description contains a COMPLETE recipe with name, at least 2 ingredients, and at least 2 instruction steps
- recipe: populate ONLY if hasCompleteRecipe is true

If the description only mentions a recipe but doesn't include full ingredients and steps, set hasCompleteRecipe to false.`,
		title, description, tagsStr, author)

	config := &genai.GenerateContentConfig{
		ResponseMIMEType:   "application/json",
		ResponseJsonSchema: buildRecipeDetectionSchema(),
	}

	result, err := client.Models.GenerateContent(ctx, "gemini-2.5-flash-lite", genai.Text(prompt), config)
	if err != nil {
		return nil, fmt.Errorf("failed to generate content: %w", err)
	}

	responseText := result.Text()
	c.logInfo("Received Gemini response", map[string]interface{}{
		"gemini_response": responseText,
	})

	// Parse into intermediate type
	var rawDetection geminiDetectionResponse
	if err := json.Unmarshal([]byte(responseText), &rawDetection); err != nil {
		return nil, fmt.Errorf("failed to parse Gemini response: %w (response: %s)", err, responseText)
	}

	// Convert to final result with proper Recipe type
	detection := &RecipeDetectionResult{
		IsRecipe:          rawDetection.IsRecipe,
		Confidence:        rawDetection.Confidence,
		HasCompleteRecipe: rawDetection.HasCompleteRecipe,
		Recipe:            convertGeminiRecipeToRecipe(rawDetection.Recipe),
	}

	c.logInfo("Recipe detection complete", map[string]any{
		"isRecipe":          detection.IsRecipe,
		"confidence":        detection.Confidence,
		"hasCompleteRecipe": detection.HasCompleteRecipe,
	})

	return detection, nil
}

// ExtractRecipeFromTranscript uses Gemini to extract a structured recipe from transcript text
func (c *GeminiClient) ExtractRecipeFromTranscript(transcript, title, author, thumbnail string) (*Recipe, error) {
	if c.apiKey == "" {
		return nil, fmt.Errorf("GEMINI_API_KEY environment variable is not set")
	}

	ctx := context.Background()
	client, err := genai.NewClient(ctx, &genai.ClientConfig{
		APIKey:  c.apiKey,
		Backend: genai.BackendGeminiAPI,
	})
	if err != nil {
		return nil, fmt.Errorf("failed to create Gemini client: %w", err)
	}

	prompt := fmt.Sprintf(`Extract a recipe from this video transcript.

Title: %s
Author: %s
Thumbnail: %s

Transcript:
%s

Rules:
- Extract ALL ingredients mentioned with their quantities
- Extract ALL cooking steps in order
- Use ISO 8601 duration format for times (PT#H#M)
- The name should be the dish name, not the video title
- Be thorough - include every ingredient and step from the transcript
- Set image to ["%s"] and author to "%s"`,
		title, author, thumbnail, transcript, thumbnail, author)

	c.logInfo("Extracting recipe from transcript", map[string]any{
		"prompt": prompt,
	})

	config := &genai.GenerateContentConfig{
		ResponseMIMEType:   "application/json",
		ResponseJsonSchema: buildGeminiRecipeExtractionSchema(),
	}

	result, err := client.Models.GenerateContent(ctx, "gemini-2.5-flash-lite", genai.Text(prompt), config)
	if err != nil {
		return nil, fmt.Errorf("failed to generate content: %w", err)
	}

	responseText := result.Text()
	c.logInfo("Received Gemini extraction response", map[string]interface{}{
		"response": responseText,
	})

	// Parse into intermediate GeminiRecipe type
	var geminiRecipe GeminiRecipe
	if err := json.Unmarshal([]byte(responseText), &geminiRecipe); err != nil {
		return nil, fmt.Errorf("failed to parse recipe JSON: %w (response: %s)", err, responseText)
	}

	// Convert to standard Recipe format
	recipe := convertGeminiRecipeToRecipe(&geminiRecipe)

	// Validate required fields
	if recipe.Name == "" {
		return nil, fmt.Errorf("extracted recipe missing required field: name")
	}
	if len(recipe.RecipeIngredient) == 0 {
		return nil, fmt.Errorf("extracted recipe missing required field: recipeIngredient")
	}
	if len(recipe.RecipeInstructions) == 0 {
		return nil, fmt.Errorf("extracted recipe missing required field: recipeInstructions")
	}

	c.logInfo("Recipe extracted successfully", map[string]interface{}{
		"name":              recipe.Name,
		"ingredients_count": len(recipe.RecipeIngredient),
		"steps_count":       len(recipe.RecipeInstructions),
	})

	return recipe, nil
}

func (c *GeminiClient) logInfo(msg string, fields ...map[string]interface{}) {
	if c.logger != nil {
		var f map[string]interface{}
		if len(fields) > 0 {
			f = fields[0]
		}
		c.logger.Info("gemini", msg, f)
	}
}

func (c *GeminiClient) logError(msg string, fields ...map[string]interface{}) {
	if c.logger != nil {
		var f map[string]interface{}
		if len(fields) > 0 {
			f = fields[0]
		}
		c.logger.Error("gemini", msg, f)
	}
}
