#!/usr/bin/env bash
#
# Tavily Search API wrapper script
# Usage: tavily-search.sh [options] <query>
#
# Options:
#   --search-depth basic|advanced  Search depth (default: basic)
#   --max-results N                Max results 1-20 (default: 5)
#   --include-answer true|false    Include AI answer (default: true)
#   --include-images true|false    Include images (default: false)
#   --include-raw-content true|false Include raw HTML (default: false)
#   --topic general|news|finance   Topic category (default: general)
#   --days N                       Days back for news (default: 7)
#   --time-range day|week|month|year Time range filter
#   --include-domains domain1,...  Comma-separated domains to include
#   --exclude-domains domain1,...  Comma-separated domains to exclude
#

set -e

# Try to load from ~/.openclaw/.env if TAVILY_API_KEY is not set
if [[ -z "$TAVILY_API_KEY" && -f "$HOME/.openclaw/.env" ]]; then
    export $(grep -v '^#' "$HOME/.openclaw/.env" | xargs) 2>/dev/null || true
fi

# Check for API key
if [[ -z "$TAVILY_API_KEY" ]]; then
    echo '{"error": "TAVILY_API_KEY environment variable not set"}' >&2
    exit 1
fi

# Default values
SEARCH_DEPTH="basic"
MAX_RESULTS=5
INCLUDE_ANSWER="true"
INCLUDE_IMAGES="false"
INCLUDE_RAW_CONTENT="false"
TOPIC="general"
DAYS=7
TIME_RANGE=""
INCLUDE_DOMAINS=""
EXCLUDE_DOMAINS=""
QUERY=""

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --search-depth)
            SEARCH_DEPTH="$2"
            shift 2
            ;;
        --max-results)
            MAX_RESULTS="$2"
            shift 2
            ;;
        --include-answer)
            INCLUDE_ANSWER="$2"
            shift 2
            ;;
        --include-images)
            INCLUDE_IMAGES="$2"
            shift 2
            ;;
        --include-raw-content)
            INCLUDE_RAW_CONTENT="$2"
            shift 2
            ;;
        --topic)
            TOPIC="$2"
            shift 2
            ;;
        --days)
            DAYS="$2"
            shift 2
            ;;
        --time-range)
            TIME_RANGE="$2"
            shift 2
            ;;
        --include-domains)
            INCLUDE_DOMAINS="$2"
            shift 2
            ;;
        --exclude-domains)
            EXCLUDE_DOMAINS="$2"
            shift 2
            ;;
        --)
            shift
            QUERY="$*"
            break
            ;;
        -*)
            echo "Unknown option: $1" >&2
            exit 1
            ;;
        *)
            if [[ -z "$QUERY" ]]; then
                QUERY="$1"
            else
                QUERY="$QUERY $1"
            fi
            shift
            ;;
    esac
done

if [[ -z "$QUERY" ]]; then
    echo '{"error": "Query is required"}' >&2
    exit 1
fi

# Build JSON payload
JSON_PAYLOAD=$(cat <<EOF
{
    "api_key": "$TAVILY_API_KEY",
    "query": "$QUERY",
    "search_depth": "$SEARCH_DEPTH",
    "max_results": $MAX_RESULTS,
    "include_answer": $INCLUDE_ANSWER,
    "include_images": $INCLUDE_IMAGES,
    "include_raw_content": $INCLUDE_RAW_CONTENT,
    "topic": "$TOPIC",
    "days": $DAYS
EOF
)

# Add optional parameters
if [[ -n "$TIME_RANGE" ]]; then
    JSON_PAYLOAD="$JSON_PAYLOAD, \"time_range\": \"$TIME_RANGE\""
fi

if [[ -n "$INCLUDE_DOMAINS" ]]; then
    # Convert comma-separated to JSON array
    DOMAINS_JSON=$(echo "$INCLUDE_DOMAINS" | awk -F',' '{printf "["; for(i=1;i<=NF;i++) {if(i>1) printf ","; printf "\"%s\"", $i}; printf "]"}')
    JSON_PAYLOAD="$JSON_PAYLOAD, \"include_domains\": $DOMAINS_JSON"
fi

if [[ -n "$EXCLUDE_DOMAINS" ]]; then
    # Convert comma-separated to JSON array
    DOMAINS_JSON=$(echo "$EXCLUDE_DOMAINS" | awk -F',' '{printf "["; for(i=1;i<=NF;i++) {if(i>1) printf ","; printf "\"%s\"", $i}; printf "]"}')
    JSON_PAYLOAD="$JSON_PAYLOAD, \"exclude_domains\": $DOMAINS_JSON"
fi

JSON_PAYLOAD="$JSON_PAYLOAD }"

# Make the API call
curl -s -X POST https://api.tavily.com/search \
    -H "Content-Type: application/json" \
    -d "$JSON_PAYLOAD"
