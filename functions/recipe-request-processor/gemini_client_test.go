package handler

import (
	"os"
	"testing"
)

func TestGeminiClient_DetectAndExtractRecipe(t *testing.T) {
	if testing.Short() {
		t.Skip("Skipping integration test in short mode")
	}

	apiKey := os.Getenv("GEMINI_API_KEY")
	if apiKey == "" {
		t.Skip("GEMINI_API_KEY not set, skipping Gemini integration test")
	}

	tests := []struct {
		name                  string
		title                 string
		description           string
		author                string
		tags                  []string
		wantIsRecipe          bool
		wantMinConfidence     float64
		wantHasCompleteRecipe bool
	}{
		{
			name:  "Recipe with full ingredients and steps in description",
			title: "Easy Pasta Recipe",
			description: `Here's my quick and easy pasta recipe!

Ingredients:
- 400g spaghetti
- 2 cloves garlic, minced
- 1/4 cup olive oil
- 1 can crushed tomatoes
- Fresh basil
- Salt and pepper to taste

Instructions:
1. Boil water and cook pasta according to package directions
2. While pasta cooks, sauté garlic in olive oil until fragrant
3. Add crushed tomatoes and simmer for 10 minutes
4. Drain pasta and toss with sauce
5. Top with fresh basil and serve

Enjoy! 🍝`,
			author:                "ChefJohn",
			tags:                  []string{"recipe", "pasta", "cooking", "easy"},
			wantIsRecipe:          true,
			wantMinConfidence:     0.9,
			wantHasCompleteRecipe: true,
		},
		{
			name:                  "Recipe mention but no full recipe",
			title:                 "Made grandma's famous cookies today!",
			description:           "These cookies turned out amazing! Link in bio for the recipe. #cookies #baking",
			author:                "HomeChef",
			tags:                  []string{"cookies", "baking", "homemade"},
			wantIsRecipe:          true,
			wantMinConfidence:     0.5,
			wantHasCompleteRecipe: false,
		},
		{
			name:                  "Not a recipe - travel vlog",
			title:                 "My trip to Paris!",
			description:           "Had an amazing time exploring the Eiffel Tower and Louvre. The croissants were delicious!",
			author:                "TravelBlogger",
			tags:                  []string{"travel", "paris", "vacation"},
			wantIsRecipe:          false,
			wantMinConfidence:     0.0,
			wantHasCompleteRecipe: false,
		},
	}

	client := NewGeminiClient(nil)

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			result, err := client.DetectAndExtractRecipe(tt.title, tt.description, tt.author, tt.tags)
			if err != nil {
				t.Fatalf("DetectAndExtractRecipe failed: %v", err)
			}

			if result.IsRecipe != tt.wantIsRecipe {
				t.Errorf("IsRecipe = %v, want %v", result.IsRecipe, tt.wantIsRecipe)
			}

			if result.Confidence < tt.wantMinConfidence {
				t.Errorf("Confidence = %v, want >= %v", result.Confidence, tt.wantMinConfidence)
			}

			if result.HasCompleteRecipe != tt.wantHasCompleteRecipe {
				t.Errorf("HasCompleteRecipe = %v, want %v", result.HasCompleteRecipe, tt.wantHasCompleteRecipe)
			}

			if tt.wantHasCompleteRecipe && result.Recipe != nil {
				if result.Recipe.Name == "" {
					t.Error("Expected recipe name but got empty")
				}
				if len(result.Recipe.RecipeIngredient) < 2 {
					t.Errorf("Expected at least 2 ingredients, got %d", len(result.Recipe.RecipeIngredient))
				}
				if len(result.Recipe.RecipeInstructions) < 2 {
					t.Errorf("Expected at least 2 instructions, got %d", len(result.Recipe.RecipeInstructions))
				}
				t.Logf("Extracted recipe: %s with %d ingredients and %d steps",
					result.Recipe.Name,
					len(result.Recipe.RecipeIngredient),
					len(result.Recipe.RecipeInstructions))
			}
		})
	}
}

func TestGeminiClient_ExtractRecipeFromTranscript(t *testing.T) {
	if testing.Short() {
		t.Skip("Skipping integration test in short mode")
	}

	apiKey := os.Getenv("GEMINI_API_KEY")
	if apiKey == "" {
		t.Skip("GEMINI_API_KEY not set, skipping Gemini integration test")
	}

	transcript := `Hey everyone, welcome back to my channel! Today I'm going to show you how to make 
the most amazing chocolate chip cookies. Let me show you what ingredients you'll need.

First, we need two and a quarter cups of all-purpose flour. Then we need one teaspoon of baking soda 
and one teaspoon of salt. For the butter, we'll use one cup of softened butter at room temperature.
We also need three-quarters cup of granulated sugar and three-quarters cup of packed brown sugar.
Two large eggs and two teaspoons of vanilla extract. And of course, two cups of chocolate chips.

Alright, let's get started! First, preheat your oven to 375 degrees Fahrenheit. 
In a small bowl, whisk together the flour, baking soda, and salt. Set that aside.

In a large bowl, cream together the butter, granulated sugar, and brown sugar until light and fluffy.
This should take about 3-4 minutes with an electric mixer. 

Now add in the eggs one at a time, mixing well after each addition. Then add the vanilla extract.

Gradually add the flour mixture to the wet ingredients, mixing on low speed until just combined.
Don't overmix! Fold in the chocolate chips.

Drop rounded tablespoons of dough onto ungreased baking sheets. Bake for 9-11 minutes or until 
golden brown. Let them cool on the baking sheet for a few minutes before transferring to a wire rack.

And there you have it! The perfect chocolate chip cookies. They're crispy on the edges and 
chewy in the middle. If you enjoyed this recipe, don't forget to like and subscribe!`

	client := NewGeminiClient(nil)

	recipe, err := client.ExtractRecipeFromTranscript(
		transcript,
		"Perfect Chocolate Chip Cookies",
		"BakingWithSarah",
		"https://example.com/thumbnail.jpg",
	)
	if err != nil {
		t.Fatalf("ExtractRecipeFromTranscript failed: %v", err)
	}

	if recipe.Name == "" {
		t.Error("Expected recipe name")
	}
	t.Logf("Recipe name: %s", recipe.Name)

	if len(recipe.RecipeIngredient) < 5 {
		t.Errorf("Expected at least 5 ingredients, got %d", len(recipe.RecipeIngredient))
	}
	t.Logf("Ingredients (%d):", len(recipe.RecipeIngredient))
	for i, ing := range recipe.RecipeIngredient {
		if i < 5 {
			t.Logf("  - %s", ing)
		}
	}

	if len(recipe.RecipeInstructions) < 3 {
		t.Errorf("Expected at least 3 instructions, got %d", len(recipe.RecipeInstructions))
	}
	t.Logf("Instructions (%d steps)", len(recipe.RecipeInstructions))
}
