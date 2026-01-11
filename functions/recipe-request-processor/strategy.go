package handler

// FetchStrategy defines the interface for recipe fetching strategies
type FetchStrategy interface {
	// Fetch attempts to fetch and parse a recipe from the given URL
	Fetch(url string) (*Recipe, error)

	// CanHandle returns true if this strategy can handle the given URL
	CanHandle(url string) bool

	// ShouldCallNext determines if the next strategy should be attempted after an error
	ShouldCallNext(err error) bool

	// Name returns the strategy name for logging purposes
	Name() string
}

// StrategyExecutor executes fetch strategies in order until one succeeds
type StrategyExecutor struct {
	strategies []FetchStrategy
}

// NewStrategyExecutor creates a new executor with the given strategies
func NewStrategyExecutor(strategies ...FetchStrategy) *StrategyExecutor {
	return &StrategyExecutor{strategies: strategies}
}

// Execute tries each strategy in order until one succeeds or all fail
func (e *StrategyExecutor) Execute(url string, logger *Logger) (*Recipe, error) {
	var lastErr error

	for i, strategy := range e.strategies {
		// Check if this strategy can handle the URL
		if !strategy.CanHandle(url) {
			if logger != nil {
				logger.Info("strategy", "Strategy cannot handle URL, skipping", map[string]interface{}{
					"strategy": strategy.Name(),
				})
			}
			continue
		}

		if logger != nil {
			logger.Info("strategy", "Attempting to fetch recipe", map[string]interface{}{
				"strategy": strategy.Name(),
			})
		}

		recipe, err := strategy.Fetch(url)
		if err == nil {
			if logger != nil {
				logger.Info("strategy", "Recipe fetched successfully", map[string]interface{}{
					"strategy": strategy.Name(),
				})
			}
			return recipe, nil
		}

		lastErr = err

		// Check if we should try the next strategy
		isLastStrategy := i == len(e.strategies)-1
		if !isLastStrategy && strategy.ShouldCallNext(err) {
			if logger != nil {
				logger.Info("strategy", "Strategy failed, trying next", map[string]interface{}{
					"strategy": strategy.Name(),
					"error":    err.Error(),
				})
			}
			continue
		}

		// Either it's the last strategy or the error is not retryable
		if logger != nil {
			logger.Error("strategy", "Strategy failed", map[string]interface{}{
				"strategy": strategy.Name(),
				"error":    err.Error(),
			})
		}
		break
	}

	return nil, lastErr
}
