package handler

import (
	"errors"
	"os"
	"testing"
)

func TestSocialMediaStrategy_CanHandle(t *testing.T) {
	strategy := NewSocialMediaStrategy(nil)

	tests := []struct {
		name string
		url  string
		want bool
	}{
		// Instagram URLs
		{"Instagram post", "https://www.instagram.com/p/ABC123/", true},
		{"Instagram reel", "https://www.instagram.com/reel/ABC123/", true},
		{"Instagram short URL", "https://instagr.am/p/ABC123/", true},

		// TikTok URLs
		{"TikTok video", "https://www.tiktok.com/@user/video/123456", true},
		{"TikTok short URL", "https://vm.tiktok.com/ABC123/", true},

		// YouTube URLs
		{"YouTube video", "https://www.youtube.com/watch?v=ABC123", true},
		{"YouTube short URL", "https://youtu.be/ABC123", true},
		{"YouTube shorts", "https://www.youtube.com/shorts/ABC123", true},

		// Non-social media URLs
		{"Recipe website", "https://www.allrecipes.com/recipe/123", false},
		{"Blog", "https://myblog.com/chocolate-cake", false},
		{"Random website", "https://example.com/page", false},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			got := strategy.CanHandle(tt.url)
			if got != tt.want {
				t.Errorf("CanHandle(%q) = %v, want %v", tt.url, got, tt.want)
			}
		})
	}
}

func TestSocialMediaStrategy_ShouldCallNext(t *testing.T) {
	strategy := NewSocialMediaStrategy(nil)

	tests := []struct {
		name string
		err  error
		want bool
	}{
		{"Not social media URL", ErrNotSocialMediaURL, true},
		{"Not a recipe", ErrNotARecipe, false},
		{"Low confidence", ErrLowConfidence, false},
		{"Nil error", nil, false},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			got := strategy.ShouldCallNext(tt.err)
			if got != tt.want {
				t.Errorf("ShouldCallNext(%v) = %v, want %v", tt.err, got, tt.want)
			}
		})
	}
}

func TestSocialMediaStrategy_Name(t *testing.T) {
	strategy := NewSocialMediaStrategy(nil)
	if got := strategy.Name(); got != "SocialMedia" {
		t.Errorf("Name() = %v, want %v", got, "SocialMedia")
	}
}

func TestIsSocialMediaURL(t *testing.T) {
	tests := []struct {
		url  string
		want bool
	}{
		{"https://www.instagram.com/p/ABC123/", true},
		{"https://INSTAGRAM.COM/p/ABC123/", true}, // Case insensitive
		{"https://www.tiktok.com/@user/video/123", true},
		{"https://youtube.com/watch?v=abc", true},
		{"https://youtu.be/abc", true},
		{"https://www.allrecipes.com/recipe/123", false},
		{"https://example.com", false},
	}

	for _, tt := range tests {
		t.Run(tt.url, func(t *testing.T) {
			got := isSocialMediaURL(tt.url)
			if got != tt.want {
				t.Errorf("isSocialMediaURL(%q) = %v, want %v", tt.url, got, tt.want)
			}
		})
	}
}

// Integration test - requires API keys
func TestSocialMediaStrategy_Fetch_YouTube(t *testing.T) {
	if testing.Short() {
		t.Skip("Skipping integration test in short mode")
	}

	supadataKey := os.Getenv("SUPADATA_API_KEY")
	geminiKey := os.Getenv("GEMINI_API_KEY")
	if supadataKey == "" || geminiKey == "" {
		t.Skip("SUPADATA_API_KEY or GEMINI_API_KEY not set, skipping integration test")
	}

	strategy := NewSocialMediaStrategy(nil)

	// Test with a known recipe video
	// Note: This test validates the integration works, but the specific video
	// may or may not be detected as a recipe depending on its metadata
	url := "https://www.youtube.com/watch?v=Lt1u6N7lueM"
	
	recipe, err := strategy.Fetch(url)
	
	// The test passes if:
	// 1. We successfully extract a recipe, OR
	// 2. We get a "not a recipe" or "low confidence" error (valid detection)
	if err != nil {
		if errors.Is(err, ErrNotARecipe) || errors.Is(err, ErrLowConfidence) {
			t.Logf("Video correctly identified as not a recipe or low confidence: %v", err)
			return
		}
		t.Fatalf("Unexpected error: %v", err)
	}

	if recipe != nil {
		t.Logf("Extracted recipe: %s", recipe.Name)
		t.Logf("Ingredients: %d", len(recipe.RecipeIngredient))
		t.Logf("Instructions: %d", len(recipe.RecipeInstructions))

		if recipe.Name == "" {
			t.Error("Expected recipe name")
		}
		if len(recipe.RecipeIngredient) == 0 {
			t.Error("Expected at least one ingredient")
		}
		if len(recipe.RecipeInstructions) == 0 {
			t.Error("Expected at least one instruction")
		}
	}
}

func TestSocialMediaStrategy_Fetch_NonSocialMedia(t *testing.T) {
	strategy := NewSocialMediaStrategy(nil)

	_, err := strategy.Fetch("https://www.allrecipes.com/recipe/123")
	if err != ErrNotSocialMediaURL {
		t.Errorf("Expected ErrNotSocialMediaURL, got %v", err)
	}
}
