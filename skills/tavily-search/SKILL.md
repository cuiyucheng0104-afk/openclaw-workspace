---
name: tavily_search
description: Web search using Tavily API - AI-powered search with extracted content
---

# Tavily Search Skill

This skill provides web search capabilities using the Tavily API, which offers AI-powered search with intelligent content extraction.

## API Key Setup

The skill expects the Tavily API key to be available in the environment variable `TAVILY_API_KEY`.

You can set it in your shell profile or in `~/.openclaw/.env`:
```
TAVILY_API_KEY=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
```

The script will automatically load the API key from `~/.openclaw/.env` if the environment variable is not already set.

## Usage

When the user asks to search the web or find information online, use the `exec` tool to call the tavily-search.sh script.

### Script Location

`~/.openclaw/workspace/skills/tavily-search/tavily-search.sh`

### Parameters

| Parameter | Description | Default |
|-----------|-------------|---------|
| `--search-depth basic\|advanced` | Search depth | basic |
| `--max-results N` | Max results (1-20) | 5 |
| `--include-answer true\|false` | Include AI answer | true |
| `--include-images true\|false` | Include images | false |
| `--include-raw-content true\|false` | Include raw HTML | false |
| `--topic general\|news\|finance` | Topic category | general |
| `--days N` | Days back for news | 7 |
| `--time-range day\|week\|month\|year` | Time range filter | - |
| `--include-domains d1,d2,...` | Domains to include | - |
| `--exclude-domains d1,d2,...` | Domains to exclude | - |

### Examples

**Basic search:**
```bash
~/.openclaw/workspace/skills/tavily-search/tavily-search.sh "最新的AI新闻"
```

**Advanced research:**
```bash
~/.openclaw/workspace/skills/tavily-search/tavily-search.sh --search-depth advanced --max-results 10 "量子计算最新进展"
```

**News search (past week):**
```bash
~/.openclaw/workspace/skills/tavily-search/tavily-search.sh --topic news --time-range week "科技新闻"
```

**Finance search:**
```bash
~/.openclaw/workspace/skills/tavily-search/tavily-search.sh --topic finance --search-depth advanced "特斯拉财报"
```

**With domain filtering:**
```bash
~/.openclaw/workspace/skills/tavily-search/tavily-search.sh --include-domains "github.com,stackoverflow.com" "Python async教程"
```

## Response Format

The API returns JSON with the following structure:
```json
{
  "query": "search query",
  "answer": "AI-generated answer...",
  "results": [
    {
      "title": "Page title",
      "url": "https://example.com",
      "content": "Extracted content...",
      "score": 0.95,
      "published_date": "2024-01-15"
    }
  ],
  "images": [...]
}
```

## Best Practices

1. **Use `--search-depth advanced`** for complex research questions
2. **Use `--topic news`** when searching for recent events
3. **Use `--include-answer true`** to get a synthesized answer
4. **Set appropriate `--time-range`** to filter by recency
5. **Use domain filters** to control source quality
6. **Parse the JSON response** and present results in a user-friendly format
