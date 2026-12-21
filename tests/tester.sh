#!/bin/bash

# Colors
RESET='\033[0m'
CYAN='\033[0;36m'
MAGENTA='\033[38;5;169m'
GREEN='\033[38;5;114m'
BLUE='\033[38;5;111m'
PINK='\033[38;5;175m'
WHITE='\033[38;5;255m'
GRAY='\033[38;5;243m'
RED='\033[38;5;167m'
YELLOW='\033[38;5;178m'
ORANGE='\033[0;33m'
CREAM='\033[38;5;222m'
SILVER='\033[38;5;250m'
BOLD='\033[1m'
INFO='\033[38;5;115m'
SUCCESS='\033[38;5;114m'
WARNING='\033[38;5;178m'
ERROR='\033[38;5;167m'
MUTED='\033[38;5;243m'
HIGHLIGHT='\033[38;5;176m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"
BENCHMARK_DIR="$SCRIPT_DIR/benchmark"

# Counters
TOTAL=0
PASSED=0
FAILED=0
LEAKS=0

# Array to store failed tests
declare -a FAILED_TESTS

# Default settings
DEBUG_MODE=0
VALGRIND_MODE=0
RUN_ALL_TESTS=0
RUN_ERROR_TESTS=0
RUN_VALID_TESTS=0
RUN_PERMUTATION_TESTS=0
RUN_PERFORMANCE_TESTS=0
RUN_BENCHMARK_TESTS=0
VERBOSE=0

# Default values
CUSTOM_SIZE=0
CUSTOM_COUNT=10
CUSTOM_STRATEGY=""
CUSTOM_DISORDER=""
POSITIONAL_ARGS=0

# Performance test configuration
PERF_TEST_DEFAULT=10
PERF_TEST_100=10
PERF_TEST_500=5

# Performance status icons
#ICON_EXCELLENT="⭐"
#ICON_GOOD="✓"
#ICON_PASS="●"
#ICON_FAILED="✗"
#ICON_LEAK="⚠"
ICON_EXCELLENT=""
ICON_GOOD=""
ICON_PASS=""
ICON_FAILED=""
ICON_LEAK=""

# Benchmark configuration
BENCHMARK_TEST_100=100
BENCHMARK_TEST_500=100

declare -A BENCHMARK_INPUTS
declare -A BENCHMARK_RESULTS

BENCHMARK_TARGETS=(
    0.05 0.15 0.25 0.35 0.45
    0.55 0.65 0.75 0.85 0.95
)

BENCHMARK_SEEDS_100=(
    14931 27843 9199 31670 16965 22321 29347 9024 31377 1455
    32216 18393 23095 20909 12260 1833 19324 24791 8408 19364
    9455 11076 21819 6243 4220 30253 30029 27590 9715 5750
    20386 11757 7909 4025 12692 31413 14239 7075 6436 2394
    28140 22902 16021 11025 22873 6251 22129 30047 5843 3307
    29446 11141 3416 10165 28455 31097 195 13240 21023 2038
    18126 29020 9641 2351 8805 23251 31435 16546 4697 21397
    25299 2775 31683 30056 3195 29180 20060 18138 25760 12641
    20888 17649 7205 30403 10503 21757 8154 21105 17348 25653
    20412 30879 3516 18563 931 10206 5153 27346 27982 14465
)

BENCHMARK_SEEDS_500=(
    29302 13044 10300 4032 21996 20698 24169 26974 19516 12048
    13328 23926 20381 12129 8384 15138 26946 1077 24532 13382
    24530 29870 31411 25916 2550 21577 21109 12378 6704 11418
    20019 7922 19337 21419 28219 30492 19443 8316 8584 26463
    8178 13400 26774 17177 27744 11575 2554 19636 6750 4265
    2548 7257 7925 22533 6595 15230 8260 31837 25220 4114
    32418 22438 19178 5371 6282 14510 3269 7501 12869 28566
    32372 31065 31581 24936 9229 28354 21097 19348 32188 15123
    22035 26750 8689 23181 29796 25214 20222 4424 16132 25891
    24374 6699 20291 22572 6472 30558 31000 30649 31120 19096
)

# Print Header
print_header()
{
	clear
	printf '%b' "$ORANGE"
	printf "╔═════════════════════════════════════════════════════════════════════════════╗\n"
	printf "║                                                                             ║\n"
	printf "║  ██████╗ ██╗   ██╗███████╗██╗  ██╗      ███████╗██╗    ██╗ █████╗ ██████╗   ║\n"
	printf "║  ██╔══██╗██║   ██║██╔════╝██║  ██║      ██╔════╝██║    ██║██╔══██╗██╔══██╗  ║\n"
	printf "║  ██████╔╝██║   ██║███████╗███████║      ███████╗██║ █╗ ██║███████║██████╔╝  ║\n"
	printf "║  ██╔═══╝ ██║   ██║╚════██║██╔══██║      ╚══════╝██║███╗██║██╔══██║██╔═══╝   ║\n"
	printf "║  ██║     ╚██████╔╝███████║██║  ██║█████╗███████║╚███╔███╔╝██║  ██║██║       ║\n"
	printf "║  ╚═╝      ╚═════╝ ╚══════╝╚═╝  ╚═╝╚════╝╚══════╝ ╚══╝╚══╝ ╚═╝  ╚═╝╚═╝       ║\n"
	printf "╠═════════════════════════════════════════════════════════════════════════════╣\n"
	printf "║                              %bPush_Swap Tester 1.0%b                           ║\n" "$CREAM" "$ORANGE"
	printf "║                 %bCreated by %bjenofoma, mkohoute%b • 42 Prague 2026%b              ║\n" "$SILVER" "$BOLD$CREAM" "$RESET$SILVER" "$ORANGE"
	printf "╚═════════════════════════════════════════════════════════════════════════════╝\n"
	printf '\n%b' "$RESET"
}

# Print Section
print_section()
{
    printf '\n'
    printf '%b╔═════════════════════════════════════════════════════════════════════════════╗%b\n' "$BOLD$BLUE" "$RESET"
    printf '%b║%b  %s%b\n' "$BOLD$BLUE" "$WHITE" "$1" "$RESET"
    printf '%b╚═════════════════════════════════════════════════════════════════════════════╝%b\n' "$BOLD$BLUE" "$RESET"
    printf '\n'
}

show_usage()
{
    printf '\n%bUsage:%b\n' "$BOLD$WHITE" "$RESET"
    printf '  ./test.sh [OPTIONS] [SIZE] [COUNT]\n\n'

    printf '%bTEST SUITES:%b\n' "$BOLD$WHITE" "$RESET"
    printf '  %b%-34s%b %s\n' "$GREEN" '-h, --help'        "$RESET" 'Show this help message'
    printf '  %b%-34s%b %s\n' "$GREEN" '-a, --all'         "$RESET" 'Run all test suites'
    printf '  %b%-34s%b %s\n' "$GREEN" '--error'            "$RESET" 'Run error tests'
    printf '  %b%-34s%b %s\n' "$GREEN" '--valid'            "$RESET" 'Run valid tests'
    printf '  %b%-34s%b %s\n' "$GREEN" '--permutation'     "$RESET" 'Run permutation tests'
    printf '  %b%-34s%b %s\n' "$GREEN" '--performance'     "$RESET" 'Run performance tests'
    printf '  %b%-34s%b %s\n' "$GREEN" '--benchmark'       "$RESET" 'Run benchmark tests'

    printf '\n%bOPTIONS:%b\n' "$BOLD$WHITE" "$RESET"
    printf '  %b%-34s%b %s\n' "$GREEN" '--debug'            "$RESET" 'Enable debug mode (UBSan + ASan)'
    printf '  %b%-34s%b %s\n' "$GREEN" '--valgrind'         "$RESET" 'Enable valgrind mode'
    printf '  %b%-34s%b %s\n' "$GREEN" '-v, --verbose'      "$RESET" 'Show detailed output'

    printf '\n%bSTRATEGY:%b\n' "$BOLD$WHITE" "$RESET"
    printf '  %b%-34s%b %s\n' "$GREEN" '-s, --simple'       "$RESET" 'Use Simple strategy'
    printf '  %b%-34s%b %s\n' "$GREEN" '-m, --medium'       "$RESET" 'Use Medium strategy'
    printf '  %b%-34s%b %s\n' "$GREEN" '-c, --complex'      "$RESET" 'Use Complex strategy'

    printf '\n%bCUSTOM PERFORMANCE TESTS:%b\n' "$BOLD$WHITE" "$RESET"
    printf '  %b%-34s%b %s\n' "$GREEN" '-d, --disorder VALUE' "$RESET" 'Set target disorder (0.0 - 1.0)'
    printf '  %b%-34s%b %s\n' "$GREEN" 'SIZE'                  "$RESET" 'Number of elements to sort'
    printf '  %b%-34s%b %s\n' "$GREEN" 'COUNT'                 "$RESET" 'Number of test iterations'

    printf '\n%bEXAMPLES:%b\n' "$BOLD$WHITE" "$RESET"
    printf '  %b./test.sh%b                         # Show usage\n' "$ORANGE" "$RESET"
    printf '  %b./test.sh --all%b                   # Run all test suites\n' "$ORANGE" "$RESET"
    printf '  %b./test.sh --error%b                 # Run error tests only\n' "$ORANGE" "$RESET"
    printf '  %b./test.sh --all --valgrind%b        # Run all tests with valgrind\n' "$ORANGE" "$RESET"
    printf '  %b./test.sh --error --debug%b         # Run error tests in debug mode (UBSan + ASan)\n' "$ORANGE" "$RESET"
    printf '  %b./test.sh --performance -s%b        # Run performance tests with Simple strategy\n' "$ORANGE" "$RESET"
    printf '  %b./test.sh 100 20%b                  # 100 numbers, 20 iterations\n' "$ORANGE" "$RESET"
    printf '  %b./test.sh -d 0.5 100 20%b           # 100 numbers, disorder ~0.5, 20 iterations\n' "$ORANGE" "$RESET"
    printf '  %b./test.sh -d 0.9 500 10%b           # 500 numbers, disorder ~0.9, 10 iterations\n\n' "$ORANGE" "$RESET"
}

# Run all tests when no arguments are provided
if [ $# -eq 0 ]; then
    print_header
    #show_usage
    RUN_ALL_TESTS=1
    #exit 0
fi

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case "$1" in
		-a|--all)
            RUN_ALL_TESTS=1
            shift
            ;;
        -h|--help)
            show_usage
            exit 0
            ;;
        --debug)
            DEBUG_MODE=1
            VALGRIND_MODE=0
            shift
            ;;
        --valgrind)
            VALGRIND_MODE=1
            DEBUG_MODE=0
            shift
            ;;
        -v|--verbose)
            VERBOSE=1
            shift
            ;;
		--error)
            RUN_ALL_TESTS=0
            RUN_ERROR_TESTS=1
            shift
            ;;
        --valid)
            RUN_ALL_TESTS=0
            RUN_VALID_TESTS=1
            shift
            ;;
        --permutation)
            RUN_ALL_TESTS=0
            RUN_PERMUTATION_TESTS=1
            shift
            ;;
        --performance)
            RUN_ALL_TESTS=0
            RUN_PERFORMANCE_TESTS=1
            shift
            ;;
        --benchmark)
            RUN_ALL_TESTS=0
            RUN_BENCHMARK_TESTS=1
            shift
            ;;
		 -s|--simple)
            CUSTOM_STRATEGY="--simple"
            shift
            ;;
        -m|--medium)
            CUSTOM_STRATEGY="--medium"
            shift
             ;;
        -c|--complex)
            CUSTOM_STRATEGY="--complex"
            shift
            ;;
		-d|--disorder)
            CUSTOM_DISORDER="pending"
            shift
            ;;
		[0-9]*)
			if [ "$CUSTOM_DISORDER" = "pending" ]; then
				if [[ ! "$1" =~ ^(0(\.[0-9]+)?|1(\.0+)?)$ ]]; then
					printf "%bInvalid disorder: %s%b\n" "$RED" "$1" "$RESET" >&2
					exit 1
				fi

				CUSTOM_DISORDER="$1"
				shift
				continue
			fi

			if [[ ! "$1" =~ ^[0-9]+$ ]]; then
				printf "%bInvalid argument: %s%b\n" "$RED" "$1" "$RESET" >&2
				exit 1
			fi

			POSITIONAL_ARGS=$((POSITIONAL_ARGS + 1))

			if [ "$POSITIONAL_ARGS" -eq 1 ]; then
				CUSTOM_SIZE=$((10#$1))
			elif [ "$POSITIONAL_ARGS" -eq 2 ]; then
				CUSTOM_COUNT=$((10#$1))
			else
				printf "%bToo many positional arguments%b\n" "$RED" "$RESET" >&2
				show_usage
				exit 1
			fi
			shift
			;;
        *)
            printf "%bUnknown option: %s%b\n" "$RED" "$1" "$RESET" >&2
            show_usage
            exit 1
            ;;
    esac
done

if [ "$POSITIONAL_ARGS" -gt 0 ]; then
    if [ "$CUSTOM_SIZE" -le 0 ] || [ "$CUSTOM_COUNT" -le 0 ]; then
        printf "%bSIZE and COUNT must be greater than zero%b\n" "$RED" "$RESET" >&2
        exit 1
    fi
fi

format_args()
{
    local arg
    local formatted=""

    for arg in "$@"; do
        arg="${arg//\\/\\\\}"
        arg="${arg//\"/\\\"}"
        arg="${arg//$'\t'/\\t}"
        arg="${arg//$'\n'/\\n}"
        arg="${arg//$'\r'/\\r}"

        formatted+="\"$arg\", "
    done

    printf '%s' "${formatted%, }"
}

compute_disorder()
{
    local -a numbers=("$@")
    local size=${#numbers[@]}
    local total=$((size * (size - 1) / 2))
    local inversions=0
    local i
    local j

    for ((i = 0; i < size; i++)); do
        for ((j = i + 1; j < size; j++)); do
            if [ "${numbers[i]}" -gt "${numbers[j]}" ]; then
                inversions=$((inversions + 1))
            fi
        done
    done

    awk "BEGIN { printf \"%.3f\", $inversions / $total }"
}

generate_with_disorder()
{
    local size="$1"
    local target="$2"
    local -a arr
    local total_pairs
    local target_inversions
    local current_inv=0
    local max_passes
    local i
    local next
    local tmp
    local pass

    read -r -a arr <<< "$(seq -s ' ' 1 "$size")"

    total_pairs=$((size * (size - 1) / 2))
    target_inversions=$(awk "BEGIN { printf \"%d\", int($target * $total_pairs) }")

    if [ "$target_inversions" -le 0 ]; then
        printf '%s\n' "${arr[*]}"
        return
    fi

    max_passes=$((target_inversions * 4 + size * 2))

    for ((pass = 0; pass < max_passes && current_inv < target_inversions; pass++)); do
        i=$((RANDOM % (size - 1)))
        next=$((i + 1))

        if [ "${arr[i]}" -lt "${arr[next]}" ]; then
            tmp=${arr[i]}
            arr[i]=${arr[next]}
            arr[next]=$tmp
            current_inv=$((current_inv + 1))
        fi
    done

    printf '%s\n' "${arr[*]}"
}

generate_benchmark_inputs()
{
    local size="$1"
    local test_count
    local output_file="$BENCHMARK_DIR/benchmark_$size.txt"
    local i
    local rank
    local seed_index
    local seed
    local target

    case "$size" in
        100)
            test_count=$BENCHMARK_TEST_100
            ;;
        500)
            test_count=$BENCHMARK_TEST_500
            ;;
        *)
            printf '%bUnsupported benchmark size: %s%b\n' \
                "$RED" "$size" "$RESET"
            return 1
            ;;
    esac

    mkdir -p "$BENCHMARK_DIR"
    : > "$output_file"

    for ((i = 0; i < test_count; i++)); do
        rank=$((i % 10))
        seed_index=$((rank * 10 + i / 10))
        target=${BENCHMARK_TARGETS[$rank]}

        if [ "$size" -eq 100 ]; then
            seed=${BENCHMARK_SEEDS_100[$seed_index]}
        else
            seed=${BENCHMARK_SEEDS_500[$seed_index]}
        fi

        (
            RANDOM=$seed
            generate_with_disorder "$size" "$target"
        ) >> "$output_file"

        printf '\r%bGenerating %d-element inputs: %d/%d [%s disorder]%b\033[K' \
            "$CYAN" "$size" "$((i + 1))" "$test_count" "$target" "$RESET"
    done

    printf '\n'
}

prepare_benchmark_inputs()
{
    local file_100="$BENCHMARK_DIR/benchmark_100.txt"
    local file_500="$BENCHMARK_DIR/benchmark_500.txt"

    if [ ! -s "$file_100" ]; then
        printf '%bGenerating benchmark inputs for 100 elements...%b\n' \
            "$YELLOW" "$RESET"
        generate_benchmark_inputs 100 || return 1
    else
        printf '%bUsing existing benchmark inputs: %s%b\n' \
            "$GREEN" "$file_100" "$RESET"
    fi

    if [ ! -s "$file_500" ]; then
        printf '%bGenerating benchmark inputs for 500 elements...%b\n' \
            "$YELLOW" "$RESET"
        generate_benchmark_inputs 500 || return 1
    else
        printf '%bUsing existing benchmark inputs: %s%b\n' \
            "$GREEN" "$file_500" "$RESET"
    fi
}

# Get performance color based on operation count
get_perf_color()
{
    local size=$1
    local ops=$2

    case $size in
        3)
            if [ "$ops" -le 3 ]; then
                printf '%s' "$GREEN"
            elif [ "$ops" -le 5 ]; then
                printf '%s' "$YELLOW"
            else
                printf '%s' "$RED"
            fi
            ;;
        5)
            if [ "$ops" -le 12 ]; then
                printf '%s' "$GREEN"
			elif [ "$ops" -le 15 ]; then
                printf '%s' "$YELLOW"
            else
                printf '%s' "$RED"
            fi
            ;;
        100)
            if [ "$ops" -lt 700 ]; then
                printf '%s' "$GREEN"
            elif [ "$ops" -lt 1500 ]; then
                printf '%s' "$CYAN"
            elif [ "$ops" -lt 2000 ]; then
                printf '%s' "$YELLOW"
            else
                printf '%s' "$RED"
            fi
            ;;
        500)
            if [ "$ops" -lt 5500 ]; then
                printf '%s' "$GREEN"
            elif [ "$ops" -lt 8000 ]; then
                printf '%s' "$CYAN"
            elif [ "$ops" -lt 12000 ]; then
                printf '%s' "$YELLOW"
            else
                printf '%s' "$RED"
            fi
            ;;
        *)
            printf '%s' "$CYAN"
            ;;
    esac
}

get_perf_label()
{
    local size=$1
    local ops=$2

    case $size in
        3)
            if [ "$ops" -le 3 ]; then
                printf '%s' "$ICON_EXCELLENT GOOD"
            elif [ "$ops" -le 5 ]; then
                printf '%s' "$ICON_GOOD PASS"
            else
                printf '%s' "$ICON_FAILED TOO MANY"
            fi
            ;;
        5)
            if [ "$ops" -lt 12 ]; then
                printf '%s' "$ICON_EXCELLENT GOOD"
            elif [ "$ops" -lt 15 ]; then
                printf '%s' "$ICON_GOOD PASS"
            else
                printf '%s' "$ICON_FAILED TOO MANY"
            fi
            ;;
		100)
            if [ "$ops" -lt 700 ]; then
                printf '%s' "$ICON_EXCELLENT EXCELLENT"
            elif [ "$ops" -lt 1500 ]; then
                printf '%s' "$ICON_GOOD GOOD"
            elif [ "$ops" -lt 2000 ]; then
                printf '%s' "$ICON_PASS PASS"
            else
                printf '%s' "$ICON_FAILED TOO MANY"
            fi
            ;;	
        500)
            if [ "$ops" -lt 5500 ]; then
                printf '%s' "$ICON_EXCELLENT EXCELLENT"
            elif [ "$ops" -lt 8000 ]; then
                printf '%s' "$ICON_GOOD GOOD"
            elif [ "$ops" -lt 12000 ]; then
                printf '%s' "$ICON_PASS PASS"
            else
                printf '%s' "$ICON_FAILED TOO MANY"
            fi
            ;;
        *)
            printf '%s' ""
            ;;
    esac
}

get_perf_test_runs()
{
    case "$1" in
        100)
            printf '%s' "$PERF_TEST_100"
            ;;
        500)
            printf '%s' "$PERF_TEST_500"
            ;;
        *)
            printf '%s' "$PERF_TEST_DEFAULT"
            ;;
    esac
}

# TESTERS

# Test error cases
run_error_test()
{
    local test_name="$1"
    shift
    local args=("$@")
    local input
    local output
    local status
    local sanitizer_error

    TOTAL=$((TOTAL + 1))

    input=$(format_args "${args[@]}")

    if [ "$VALGRIND_MODE" -eq 1 ] && command -v valgrind &> /dev/null; then
        valgrind --leak-check=full --show-leak-kinds=all \
            --errors-for-leak-kinds=all --error-exitcode=42 \
            "$ROOT_DIR/push_swap" "${args[@]}" \
            > /tmp/ps_output.log 2> /tmp/ps_valgrind.log
        status=$?

        if [ "$status" -eq 42 ]; then
            LEAKS=$((LEAKS + 1))

            printf '%b⚠ LEAK%b %s: Memory error detected!\n' \
                "$YELLOW" "$RESET" "$test_name"

            if [ "$VERBOSE" -eq 1 ]; then
                cat /tmp/ps_valgrind.log
            fi

            FAILED=$((FAILED + 1))
            FAILED_TESTS+=("$test_name - Memory error")
            return
        fi

        if [ "$status" -ne 1 ] && [ "$status" -ne 0 ]; then
            printf '%b✗ FAIL%b %s: Valgrind error (exit code %d)\n' \
                "$RED" "$RESET" "$test_name" "$status"

            FAILED=$((FAILED + 1))
            FAILED_TESTS+=("$test_name - Valgrind error")
            return
        fi

        output=$(cat /tmp/ps_valgrind.log /tmp/ps_output.log)

    elif [ "$DEBUG_MODE" -eq 1 ]; then
        "$ROOT_DIR/push_swap" "${args[@]}" \
            > /tmp/ps_output.log 2> /tmp/ps_debug.log
        status=$?

        sanitizer_error=0

        if grep -Eq \
            'runtime error:|ERROR: (AddressSanitizer|LeakSanitizer)|AddressSanitizer:|UndefinedBehaviorSanitizer:' \
            /tmp/ps_debug.log; then
            sanitizer_error=1
        fi

        if [ "$sanitizer_error" -eq 1 ]; then
            if [ "$VERBOSE" -eq 1 ]; then
                cat /tmp/ps_debug.log
            fi

            printf '%b✗ FAIL%b %s: Sanitizer error\n' \
                "$RED" "$RESET" "$test_name"

            FAILED=$((FAILED + 1))
            FAILED_TESTS+=("$test_name - Sanitizer error")
            return
        fi

        output=$(cat /tmp/ps_debug.log /tmp/ps_output.log)

    else
        output=$("$ROOT_DIR/push_swap" "${args[@]}" 2>&1)
        status=$?
    fi

    if grep -qx 'Error' <<< "$output"; then
        printf '%b✓ PASS%b %s %b[%s]%b\n' \
            "$GREEN" "$RESET" "$test_name" "$GRAY" "$input" "$RESET"
        PASSED=$((PASSED + 1))
    else
        printf '%b✗ FAIL%b %s: Expected 'Error', got: '%s'\n' \
            "$RED" "$RESET" "$test_name" "$output"

        FAILED=$((FAILED + 1))
        FAILED_TESTS+=("$test_name - Expected Error, got: $output")
    fi
}

# Test function for valid cases with method support
run_valid_test()
{
    local test_name="$1"
    local method_flag=""

    if [[ "$2" == --* ]]; then
        method_flag="$2"
        shift
    fi

    shift
    local args=("$@")
    local cmd=("$ROOT_DIR/push_swap")
    local input
    local result
    local ops
    local full_test_name="$test_name"
    local leak_status
    local debug_status

    TOTAL=$((TOTAL + 1))

    input=$(format_args "${args[@]}")

    if [ -n "$method_flag" ]; then
        cmd+=("$method_flag")
        full_test_name="$test_name ($method_flag)"
    fi

    if [ "$VALGRIND_MODE" -eq 1 ] && command -v valgrind &> /dev/null; then
        valgrind --leak-check=full --show-leak-kinds=all \
            --errors-for-leak-kinds=all --error-exitcode=42 \
            "${cmd[@]}" "${args[@]}" \
            > /tmp/ps_output.log 2> /tmp/ps_valgrind.log
        leak_status=$?

        if [ "$leak_status" -eq 42 ]; then
            LEAKS=$((LEAKS + 1))
            printf '%b⚠ LEAK%b %s [%s]\n' \
                "$YELLOW" "$RESET" "$full_test_name" "$input"

            if [ "$VERBOSE" -eq 1 ]; then
                cat /tmp/ps_valgrind.log
            fi

            FAILED=$((FAILED + 1))
            FAILED_TESTS+=("$full_test_name - Memory error")
            return
        fi

        if [ "$leak_status" -ne 0 ]; then
            printf '%b✗ FAIL%b %s [%s]: Valgrind error\n' \
                "$RED" "$RESET" "$full_test_name" "$input"

            FAILED=$((FAILED + 1))
            FAILED_TESTS+=("$full_test_name - Valgrind error")
            return
        fi

    elif [ "$DEBUG_MODE" -eq 1 ]; then
        "${cmd[@]}" "${args[@]}" \
            > /tmp/ps_output.log 2> /tmp/ps_debug.log
        debug_status=$?

        if [ -s /tmp/ps_debug.log ]; then
            if [ "$VERBOSE" -eq 1 ]; then
                cat /tmp/ps_debug.log
            fi

            printf '%b✗ FAIL%b %s [%s]: Sanitizer error\n' \
                "$RED" "$RESET" "$full_test_name" "$input"

            FAILED=$((FAILED + 1))
            FAILED_TESTS+=("$full_test_name - Sanitizer error")
            return
        fi

        if [ "$debug_status" -ne 0 ]; then
            printf '%b✗ FAIL%b %s [%s]: Exit code %d\n' \
                "$RED" "$RESET" "$full_test_name" "$input" "$debug_status"

            FAILED=$((FAILED + 1))
            FAILED_TESTS+=("$full_test_name - Exit code $debug_status")
            return
        fi

    else
        "${cmd[@]}" "${args[@]}" > /tmp/ps_output.log 2>/dev/null
    fi

    result=$(cat /tmp/ps_output.log | \
        "$SCRIPT_DIR/checker_linux" "${args[@]}" 2>&1)

    ops=$(wc -l < /tmp/ps_output.log)
    ops=${ops//[[:space:]]/}

    if [ "$result" = "OK" ]; then
        printf '%b✓ %bPASS%b  %-30s %b[%s] %b[%s ops]%b\n' \
            "$GREEN" "$BOLD" "$RESET" "$full_test_name" "$GRAY" "$input" \
            "$BLUE" "$ops" "$RESET"
        PASSED=$((PASSED + 1))

    elif [ "$result" = "KO" ]; then
        printf '%b✗ FAIL%b  %s [%s]: Checker says KO\n' \
            "$RED" "$RESET" "$full_test_name" "$input"
        FAILED=$((FAILED + 1))
        FAILED_TESTS+=("$full_test_name - Checker returned KO")

    else
        printf '%b✗ FAIL%b  %s [%s]: Unexpected result: %s\n' \
            "$RED" "$RESET" "$full_test_name" "$input" "$result"
        FAILED=$((FAILED + 1))
        FAILED_TESTS+=("$full_test_name - Unexpected result: $result")
    fi
}

# ============= PERMUTATION TESTS =============
PERM_COUNT=0
PERM_ERRORS=0
PERM_TOTAL_OPS=0
PERM_MIN_OPS=0
PERM_MAX_OPS=0
PERM_OPS_COUNT=0

test_perm()
{
    local n="$1"
    local perm="$2"
    local used="$3"
    local i
    local result
    local ops

    if [ "$used" -eq "$n" ]; then
        PERM_COUNT=$((PERM_COUNT + 1))

        if [ "${perm# }" = "$(seq -s ' ' 1 "$n")" ]; then
            PERM_MIN_OPS=0
            return
        fi

        result=$("$ROOT_DIR/push_swap" $perm 2>/dev/null | \
            "$SCRIPT_DIR/checker_linux" $perm 2>&1)

        ops=$("$ROOT_DIR/push_swap" $perm 2>/dev/null | wc -l)
        ops=${ops//[[:space:]]/}

        PERM_OPS_COUNT=$((PERM_OPS_COUNT + 1))
        PERM_TOTAL_OPS=$((PERM_TOTAL_OPS + ops))

        if [ "$ops" -lt "$PERM_MIN_OPS" ]; then
            PERM_MIN_OPS=$ops
        fi

        if [ "$ops" -gt "$PERM_MAX_OPS" ]; then
            PERM_MAX_OPS=$ops
        fi

        if [ "$result" != "OK" ]; then
            PERM_ERRORS=$((PERM_ERRORS + 1))
            FAILED_TESTS+=("Permutation $n: $perm - $result")
        fi
        return
    fi

    for i in $(seq 1 "$n"); do
        if [[ ! " $perm " =~ " $i " ]]; then
            test_perm "$n" "$perm $i" $((used + 1))
        fi
    done
}

run_permutation_tests()
{
    local n="$1"
    local start_count=$PERM_COUNT
    local start_errors=$PERM_ERRORS
    local start_total_ops=$PERM_TOTAL_OPS
    local start_ops_count=$PERM_OPS_COUNT
    local expected=1
    local i
    local color
    local label

    print_section "PERMUTATIONS - $n ELEMENTS"

    for ((i = 2; i <= n; i++)); do
        expected=$((expected * i))
    done

    printf '%bRunning %d tests with %d numbers...%b\n\n' \
        "$YELLOW" "$expected" "$n" "$RESET"

    test_perm "$n" "" 0

    if [ "$PERM_ERRORS" -eq "$start_errors" ]; then
        color=$(get_perf_color "$n" "$PERM_MAX_OPS")
        label=$(get_perf_label "$n" "$PERM_MAX_OPS")

        if [ "$n" -eq 3 ] || [ "$n" -eq 5 ]; then
            printf '%b✓ %bPASS%b All permutations passed. %b[%s]%b\n\n' \
                "$GREEN" "$BOLD" "$RESET" "$color" "$label" "$RESET"
        else
            printf '%b✓ %bPASS%b All permutations passed.%b\n\n' \
                "$GREEN" "$BOLD" "$RESET" "$RESET"
        fi
    else
        printf '%b✗ Errors:%b %d\n\n' \
            "$RED" "$RESET" "$((PERM_ERRORS - start_errors))"
    fi

    if [ "$PERM_COUNT" -gt "$start_count" ]; then
        printf '%bStatistics for %s numbers:%b\n' \
            "$WHITE" "$n" "$RESET"

        printf '  Min ops: %b%d%b\n' "$BLUE" "$PERM_MIN_OPS" "$RESET"
        printf '  Max ops: %b%d%b\n' "$BLUE" "$PERM_MAX_OPS" "$RESET"

        if [ "$PERM_OPS_COUNT" -gt "$start_ops_count" ]; then
            printf '  Avg ops: %b%.1f%b\n' \
                "$BLUE" \
                "$(awk "BEGIN { print ($PERM_TOTAL_OPS - $start_total_ops) / ($PERM_OPS_COUNT - $start_ops_count) }")" \
                "$RESET"
        fi
    fi

    if [ "$n" -eq 3 ] || [ "$n" -eq 5 ]; then
        printf '\n%bPerformance Thresholds (%s numbers):%b\n' \
            "$WHITE" "$n" "$RESET"

        if [ "$n" -eq 3 ]; then
            printf '  %b<= 3%b: GOOD\n' "$(get_perf_color 3 3)" "$RESET"
            printf '  %b<= 5%b: PASS\n' "$(get_perf_color 3 5)" "$RESET"
            printf '   %b> 5%b: TOO MANY\n' "$(get_perf_color 3 6)" "$RESET"
        else
            printf '  %b<= 12%b: GOOD\n' "$(get_perf_color 5 12)" "$RESET"
            printf '  %b<= 15%b: PASS\n' "$(get_perf_color 5 15)" "$RESET"
            printf '   %b> 15%b: TOO MANY\n' "$(get_perf_color 5 16)" "$RESET"
        fi
    fi

    TOTAL=$((TOTAL + 1))

    if [ "$PERM_ERRORS" -eq "$start_errors" ]; then
        PASSED=$((PASSED + 1))
    else
        FAILED=$((FAILED + 1))
    fi
}


perf_test()
{
    local size="$1"
	local method_flag="${2:-}"
	local method_name="${3:-Default}"
	local test_count="${4:-}"
	local target_disorder="${5:-}"
    local total_ops=0
    local min_ops=999999
    local max_ops=0
    local avg_ops
    local i
    local args
    local numbers
    local cmd
    local output
    local ops
    local result
    local perf_color
    local perf_label
    local disorder_val
    local test_mode="Standard"
    local leak_status
    local debug_status

    if [ -z "$test_count" ]; then
		case "$size" in
			100)
				test_count=$PERF_TEST_100
				;;
			500)
				test_count=$PERF_TEST_500
				;;
			*)
				test_count=$PERF_TEST_DEFAULT
				;;
		esac
	fi

    if [ "$DEBUG_MODE" -eq 1 ]; then
        test_mode="Debug"
    elif [ "$VALGRIND_MODE" -eq 1 ]; then
        test_mode="Valgrind"
    fi

	if [ -n "$target_disorder" ]; then
		print_section "CUSTOM PERFORMANCE TEST - $size ELEMENTS (Disorder: $target_disorder)"
	elif [ -n "$method_flag" ]; then
		if [ -n "$4" ]; then
			print_section "CUSTOM PERFORMANCE TEST - $size ELEMENTS ($method_name / $test_mode)"
		else
			print_section "PERFORMANCE TEST - $size ELEMENTS ($method_name / $test_mode)"
		fi
	elif [ -n "$4" ]; then
		print_section "CUSTOM PERFORMANCE TEST - $size ELEMENTS ($test_mode)"
	else
		print_section "PERFORMANCE TEST - $size ELEMENTS ($test_mode)"
	fi

    if [ "$test_count" -le 0 ]; then
        printf '%bInvalid performance test count: %d%b\n' \
            "$RED" "$test_count" "$RESET"
        return 1
    fi

    if [ -n "$method_flag" ]; then
        printf '%bRunning %d tests with %d numbers [%s Method]...%b\n\n' \
            "$YELLOW" "$test_count" "$size" "$method_name" "$RESET"
    else
        printf '%bRunning %d tests with %d numbers...%b\n\n' \
            "$YELLOW" "$test_count" "$size" "$RESET"
    fi

    for ((i = 1; i <= test_count; i++)); do
        if [ -n "$target_disorder" ]; then
			args=$(generate_with_disorder "$size" "$target_disorder")
		else
			args=$(seq 1 "$size" | sort -R | tr '\n' ' ')
		fi
        read -r -a numbers <<< "$args"

        cmd=("$ROOT_DIR/push_swap")

        if [ -n "$method_flag" ]; then
            cmd+=("$method_flag")
        fi

        if [ "$VALGRIND_MODE" -eq 1 ] && command -v valgrind &> /dev/null; then
            valgrind --leak-check=full --show-leak-kinds=all \
                --errors-for-leak-kinds=all --error-exitcode=42 \
                "${cmd[@]}" "${numbers[@]}" \
                > /dev/null 2> /tmp/ps_valgrind.log

            leak_status=$?

             if [ "$leak_status" -eq 42 ]; then
                LEAKS=$((LEAKS + 1))
                FAILED=$((FAILED + 1))
                TOTAL=$((TOTAL + 1))

                printf '%b⚠ LEAK%b Test %d/%d [%s]\n' \
                    "$YELLOW" "$RESET" "$i" "$test_count" "$method_name"

                if [ "$VERBOSE" -eq 1 ]; then
                    cat /tmp/ps_valgrind.log
                fi

                FAILED_TESTS+=("Performance test $i ($size numbers, $method_name) - Memory error")
                continue
            fi
        fi

        if [ "$DEBUG_MODE" -eq 1 ]; then
            output=$("${cmd[@]}" "${numbers[@]}" 2> /tmp/ps_debug.log)

            debug_status=$?

            if [ "$VERBOSE" -eq 1 ] && [ -s /tmp/ps_debug.log ]; then
                cat /tmp/ps_debug.log
            fi

            if [ -s /tmp/ps_debug.log ]; then
                printf '%b✗ FAIL%b Test %d/%d - Sanitizer error\n' \
                    "$RED" "$RESET" "$i" "$test_count"

                FAILED=$((FAILED + 1))
                FAILED_TESTS+=("Performance test $i ($size numbers, $method_name) - Sanitizer error")
                TOTAL=$((TOTAL + 1))
                continue
            fi
        else
            output=$("${cmd[@]}" "${numbers[@]}" 2>/dev/null)
        fi

        if [ -n "$output" ]; then
            ops=$(printf '%s\n' "$output" | wc -l)
            ops=${ops//[[:space:]]/}
        else
            ops=0
        fi

        result=$(printf '%s\n' "$output" | \
            "$SCRIPT_DIR/checker_linux" "${numbers[@]}" 2>&1)

        total_ops=$((total_ops + ops))

        if [ "$ops" -lt "$min_ops" ]; then
            min_ops=$ops
        fi

        if [ "$ops" -gt "$max_ops" ]; then
            max_ops=$ops
        fi

        perf_color=$(get_perf_color "$size" "$ops")
        perf_label=$(get_perf_label "$size" "$ops")
        disorder_val=$(compute_disorder "${numbers[@]}")

        if [ "$result" != "OK" ]; then
            printf '%b✗ FAIL%b Test %d/%d (%d numbers) - checker says %s %b[disorder: %s]%b\n' \
                "$RED" "$RESET" "$i" "$test_count" "$size" \
                "$result" "$PURPLE" "$disorder_val" "$RESET"

            FAILED=$((FAILED + 1))
            FAILED_TESTS+=("Performance test $i ($size numbers, $method_name) - Checker returned $result")
        else
            if [ -n "$perf_label" ]; then
                printf '%b✓ PASS%b Test %d/%d: %b[%s ops - %s]%b %b[disorder: %s]%b\n' \
                    "$GREEN" "$RESET" "$i" "$test_count" \
                    "$perf_color" "$ops" "$perf_label" "$RESET" \
                    "$GRAY" "$disorder_val" "$RESET"
            else
                printf '%b✓ PASS%b Test %d/%d: %b[%s ops]%b %b[disorder: %s]%b\n' \
                    "$GREEN" "$RESET" "$i" "$test_count" \
                    "$CYAN" "$ops" "$RESET" \
                    "$GRAY" "$disorder_val" "$RESET"
            fi

            PASSED=$((PASSED + 1))
        fi

        TOTAL=$((TOTAL + 1))
    done

    if [ "$((TOTAL))" -eq 0 ]; then
        return 1
    fi

    avg_ops=$(awk "BEGIN { printf \"%.0f\", $total_ops / $test_count }")

    if [ -n "$method_flag" ]; then
        printf '\n%bStatistics for %d numbers [%s]:%b\n' \
            "$BOLD$WHITE" "$size" "$method_name" "$RESET"
    else
        printf '\n%bStatistics for %d numbers:%b\n' \
            "$BOLD$WHITE" "$size" "$RESET"
    fi

	if [ "$size" -eq 100 ] || [ "$size" -eq 500 ]; then
		perf_color=$(get_perf_color "$size" "$min_ops")
		printf '  Min ops:  %b%5d%b\n' "$perf_color" "$min_ops" "$RESET"

		perf_color=$(get_perf_color "$size" "$max_ops")
		printf '  Max ops:  %b%5d%b\n' "$perf_color" "$max_ops" "$RESET"

		perf_color=$(get_perf_color "$size" "$avg_ops")
		printf '  Avg ops:  %b%5s%b\n' "$perf_color" "$avg_ops" "$RESET"
	else
		printf '  Min ops:  %b%5d%b\n' "$CYAN" "$min_ops" "$RESET"
		printf '  Max ops:  %b%5d%b\n' "$CYAN" "$max_ops" "$RESET"
		printf '  Avg ops:  %b%5s%b\n' "$CYAN" "$avg_ops" "$RESET"
	fi

    if [ "$size" -eq 100 ] || [ "$size" -eq 500 ]; then
        printf '\n%bLegend (%d numbers):%b\n' \
            "$BOLD$WHITE" "$size" "$RESET"

        if [ "$size" -eq 100 ]; then
            printf '  %b< 700%b   : EXCELLENT\n' "$GREEN" "$RESET"
            printf '  %b< 1500%b  : GOOD\n' "$CYAN" "$RESET"
            printf '  %b< 2000%b  : PASS\n' "$YELLOW" "$RESET"
            printf '  %b>= 2000%b : TOO MANY\n' "$RED" "$RESET"
        else
            printf '  %b< 5500%b  : EXCELLENT\n' "$GREEN" "$RESET"
            printf '  %b< 8000%b  : GOOD\n' "$CYAN" "$RESET"
            printf '  %b< 12000%b : PASS\n' "$YELLOW" "$RESET"
            printf '  %b>= 12000%b: TOO MANY\n' "$RED" "$RESET"
        fi
    fi
}

benchmark_test()
{
    local size="$1"
    local method_flag="${2:-}"
	local method_name="${3:-Default}"
    local test_count
    local input_file="$BENCHMARK_DIR/benchmark_$size.txt"
    local i=0
    local rank
    local output
    local result
    local ops
    local avg
    local total_ops=0
    local passed=0
    local failed=0
    local -a numbers
    local -a sums=()
    local -a counts=()
    local -a cmd

    case "$size" in
        100)
            test_count=$BENCHMARK_TEST_100
            ;;
        500)
            test_count=$BENCHMARK_TEST_500
            ;;
        *)
            printf '%bUnsupported benchmark size: %s%b\n' \
                "$RED" "$size" "$RESET"
            return 1
            ;;
    esac

    if [ ! -s "$input_file" ]; then
        printf '%bBenchmark input file not found: %s%b\n' \
            "$RED" "$input_file" "$RESET"
        return 1
    fi

    cmd=("$ROOT_DIR/push_swap")

    if [ -n "$method_flag" ]; then
        cmd+=("$method_flag")
    fi

    while IFS= read -r permutation && [ "$i" -lt "$test_count" ]; do
        i=$((i + 1))
        rank=$(((i - 1) % 10))

        read -r -a numbers <<< "$permutation"

        output=$("${cmd[@]}" "${numbers[@]}" 2>/dev/null)

        if [ -n "$output" ]; then
            ops=$(printf '%s\n' "$output" | wc -l)
            ops=${ops//[[:space:]]/}
        else
            ops=0
        fi

        result=$(printf '%s\n' "$output" | \
            "$SCRIPT_DIR/checker_linux" "${numbers[@]}" 2>&1)

        if [ "$result" = "OK" ]; then
            sums[$rank]=$(( ${sums[$rank]:-0} + ops ))
            counts[$rank]=$(( ${counts[$rank]:-0} + 1 ))
            total_ops=$((total_ops + ops))
            passed=$((passed + 1))
            PASSED=$((PASSED + 1))

            printf '%b✓ PASS%b Test %b%d/%d%b %b[%s disorder]%b %b[%d ops]%b %b[%s]%b\n' \
				"$GREEN" "$RESET" \
				"$WHITE" "$i" "$test_count" "$RESET" \
				"$GRAY" "${BENCHMARK_TARGETS[$rank]}" "$RESET" \
				"$CYAN" "$ops" "$RESET" \
				"$ORANGE" "$method_name" "$RESET"
        else
            failed=$((failed + 1))
            FAILED=$((FAILED + 1))
            FAILED_TESTS+=("Benchmark $size ($method_name) - Test $i: $result")

            printf '%b✗ FAIL%b Test %d/%d [%s disorder] [%s]\n' \
                "$RED" "$RESET" "$i" "$test_count" \
                "${BENCHMARK_TARGETS[$rank]}" "$result"
        fi

        TOTAL=$((TOTAL + 1))
    done < "$input_file"

    for ((rank = 0; rank < 10; rank++)); do
        if [ "${counts[$rank]:-0}" -gt 0 ]; then
            avg=$(awk "BEGIN { printf \"%.0f\", ${sums[$rank]} / ${counts[$rank]} }")
        else
            avg="N/A"
        fi

		BENCHMARK_RESULTS["$size:$method_name:$rank"]="$avg"
    done
}

print_benchmark_summary()
{
    local size="$1"
    local method
    local rank
    local value
	local color

    print_section "BENCHMARK COMPARISON - $size ELEMENTS"

    printf '%-12s' "Disorder"

    for ((rank = 0; rank < 10; rank++)); do
        printf '%8s' "${BENCHMARK_TARGETS[$rank]}"
    done

    printf '\n'

    printf '%-12s' "------------"

    for ((rank = 0; rank < 10; rank++)); do
        printf '%8s' "--------"
    done

    printf '\n'

    for method in Default Simple Medium Complex Adaptive; do
        printf '%-12s' "$method"

        for ((rank = 0; rank < 10; rank++)); do
            value="${BENCHMARK_RESULTS["$size:$method:$rank"]:-N/A}"
            if [ "$value" = "N/A" ]; then
				printf '%b%8s%b' "$GRAY" "$value" "$RESET"
			else
				color=$(get_perf_color "$size" "${value%.*}")
				printf '%b%8s%b' "$color" "$value" "$RESET"
			fi
        done

        printf '\n'
    done
	
	if [ "$size" -eq 100 ] || [ "$size" -eq 500 ]; then
        printf '\n%bLegend (%d numbers):%b\n' \
            "$BOLD$WHITE" "$size" "$RESET"

        if [ "$size" -eq 100 ]; then
            printf '  %b< 700%b   : EXCELLENT\n' "$GREEN" "$RESET"
            printf '  %b< 1500%b  : GOOD\n' "$CYAN" "$RESET"
            printf '  %b< 2000%b  : PASS\n' "$YELLOW" "$RESET"
            printf '  %b>= 2000%b : TOO MANY\n' "$RED" "$RESET"
        else
            printf '  %b< 5500%b  : EXCELLENT\n' "$GREEN" "$RESET"
            printf '  %b< 8000%b  : GOOD\n' "$CYAN" "$RESET"
            printf '  %b< 12000%b : PASS\n' "$YELLOW" "$RESET"
            printf '  %b>= 12000%b: TOO MANY\n' "$RED" "$RESET"
        fi
    fi
}

# Print failed tests summary
print_failed_tests()
{
    if [ ${#FAILED_TESTS[@]} -gt 0 ]; then
        printf '\n'
        print_section "FAILED TESTS DETAILS"
        printf '%bThe following tests failed:%b\n\n' "$RED$BOLD" "$RESET"

        for test in "${FAILED_TESTS[@]}"; do
            printf '%b  ✗%b %s\n' "$RED" "$RESET" "$test"
        done

        printf '\n'
    fi
}

# Print summary
print_summary()
{
    print_section "TEST SUMMARY"

    printf '%bTotal Tests: %b%s\n' "$BOLD$WHITE" "$CYAN" "$TOTAL"
    printf '%bPassed: %s%b\n' "$BOLD$GREEN" "$PASSED" "$RESET"
    printf '%bFailed: %s%b\n' "$BOLD$RED" "$FAILED" "$RESET"

    if [ "$LEAKS" -gt 0 ]; then
        printf '%bMemory Errors: %s%b\n' "$BOLD$YELLOW" "$LEAKS" "$RESET"
    fi

    print_failed_tests

    if [ "$FAILED" -eq 0 ] && [ "$LEAKS" -eq 0 ]; then
        printf '%b╔═════════════════════════════════════════════════════════════════════════════╗%b\n' "$GREEN" "$RESET"
        printf '%b║%b%*s%b🎉 ALL TESTS PASSED! 🎉%b%*s%b║%b\n' \
            "$GREEN" "$BOLD$WHITE" 27 "" "$RESET" "$GREEN" 27 "" "$GREEN" "$RESET"
        printf '%b╚═════════════════════════════════════════════════════════════════════════════╝%b\n' "$GREEN" "$RESET"
        exit 0
    elif [ "$FAILED" -eq 0 ]; then
        printf '%b╔══════════════════════════════════════════════════════════════╗%b\n' "$YELLOW" "$RESET"
        printf '%b║%b        Tests passed but memory errors detected! 🔧 %b         ║%b\n' \
            "$YELLOW" "$BOLD$WHITE" "$YELLOW" "$RESET"
        printf '%b╚══════════════════════════════════════════════════════════════╝%b\n' "$YELLOW" "$RESET"
        exit 1
    else
        printf '%b╔══════════════════════════════════════════════════════════════╗%b\n' "$RED" "$RESET"
        printf '%b║%b                    ❌ SOME TESTS FAILED ❌                   %b║%b\n' \
            "$RED" "$BOLD$WHITE" "$RED" "$RESET"
        printf '%b╚══════════════════════════════════════════════════════════════╝%b\n' "$RED" "$RESET"
        exit 1
    fi
}

# MAIN PROGRAM

print_header

# Compile
if [ "$RUN_ALL_TESTS" -eq 1 ] ||
    [ "$RUN_ERROR_TESTS" -eq 1 ] ||
    [ "$RUN_VALID_TESTS" -eq 1 ] ||
    [ "$RUN_PERMUTATION_TESTS" -eq 1 ] ||
    [ "$RUN_PERFORMANCE_TESTS" -eq 1 ] ||
    [ "$RUN_BENCHMARK_TESTS" -eq 1 ] ||
	[ "$CUSTOM_SIZE" -gt 0 ]; then

    # Compile
    print_section "COMPILATION"

    if [ "$DEBUG_MODE" -eq 1 ]; then
        BUILD_TARGET="debug"
    else
        BUILD_TARGET="re"
    fi

    printf "%bCompiling push_swap (%s)...%b\n" "$YELLOW" "$BUILD_TARGET" "$RESET"

    if [ "$VERBOSE" -eq 1 ]; then
        make -C "$ROOT_DIR" "$BUILD_TARGET"
    else
        make -C "$ROOT_DIR" "$BUILD_TARGET" > /dev/null 2>&1
    fi

    if [ $? -eq 0 ]; then
        printf "%b✓ Compilation successful%b\n" "$GREEN" "$RESET"
    else
        printf "%b✗ Compilation failed%b\n" "$RED" "$RESET"
        exit 1
    fi
fi

# Run all valid tests
run_valid_test_suite()
{
    # ============= NO ARGUMENTS =============
    print_section "VALID TESTS - No Arguments"

    TOTAL=$((TOTAL + 1))
    output=$("$ROOT_DIR/push_swap" 2>&1)
    status=$?

    if [ "$status" -eq 0 ] && [ -z "$output" ]; then
        printf '%b✓ %bPASS%b  %-30s [%s]\n' "$GREEN" "$BOLD" "$RESET" "No arguments" "no arguments"
        PASSED=$((PASSED + 1))
    else
        printf '%b✗ FAIL%b  No arguments: Expected exit code 0 and no output\n' \
            "$RED" "$RESET"
        FAILED=$((FAILED + 1))
        FAILED_TESTS+=("No arguments - Unexpected output or exit code")
    fi

    # ============= SINGLE NUMBER =============
    print_section "VALID TESTS - Single Number"

    run_valid_test "Single positive" 42
    run_valid_test "Single negative" -42
    run_valid_test "Zero" 0
    run_valid_test "Negative zero" -0
    run_valid_test "Plus zero" +0

    # ============= EDGE VALUES =============
	print_section "VALID TESTS - Edge Values"

	run_valid_test "INT_MAX" 2147483647
	run_valid_test "INT_MIN" -2147483648
	run_valid_test "INT_MAX and INT_MIN" 2147483647 -2147483648
	run_valid_test "INT_MIN and INT_MAX" -2147483648 2147483647
	run_valid_test "Signed edge values" +2147483647 -2147483648
	run_valid_test "With plus sign" +42
	run_valid_test "Multiple edge values" 2147483647 0 -2147483648
	run_valid_test "INT_MAX unsorted" 2147483647 1 2
	run_valid_test "INT_MIN unsorted" -2147483648 1 2
	run_valid_test "INT_MAX + INT_MIN unsorted" 2147483647 -2147483648 0
	run_valid_test "+INT_MAX" +2147483647
	run_valid_test "INT_MAX with zero" 2147483647 0
	run_valid_test "INT_MIN with zero" -2147483648 0

    # ============= ALREADY SORTED =============
    print_section "VALID TESTS - Already Sorted"

    run_valid_test "2 numbers sorted" 1 2
    run_valid_test "3 numbers sorted" 1 2 3
    run_valid_test "5 numbers sorted" 1 2 3 4 5
    run_valid_test "10 numbers sorted" 1 2 3 4 5 6 7 8 9 10
    run_valid_test "Negative sorted" -5 -3 -1 0 1 3 5
    run_valid_test "String format sorted" "1 2 3 4 5"
	run_valid_test "Negative sorted string" "-5 -3 -1 0 1 3 5"

    # ============= 2 NUMBERS =============
    print_section "VALID TESTS - 2 Numbers"

    run_valid_test "2 nums - reverse" 2 1
    run_valid_test "2 nums - sorted" 1 2
    run_valid_test "2 nums - negative" -5 42
	run_valid_test "2 nums - both negative" -1 -5
    run_valid_test "2 nums - extremes" 100 -100
    run_valid_test "2 nums - with zero" 0 1

    # ============= 3 NUMBERS =============
    print_section "VALID TESTS - 3 Numbers"

    run_valid_test "3 nums - 2 1 3" 2 1 3
    run_valid_test "3 nums - 3 2 1" 3 2 1
    run_valid_test "3 nums - 1 3 2" 1 3 2
    run_valid_test "3 nums - 3 1 2" 3 1 2
    run_valid_test "3 nums - 2 3 1" 2 3 1
    run_valid_test "3 nums - negatives" -1 -3 -2
	run_valid_test "3 nums - mixed signs" -1 2 -3

    # ============= 5 NUMBERS =============
    print_section "VALID TESTS - 5 Numbers"

    run_valid_test "5 nums - reverse" 5 4 3 2 1
    run_valid_test "5 nums - random 1" 1 5 2 4 3
    run_valid_test "5 nums - random 2" 5 1 3 4 2
    run_valid_test "5 nums - random 3" 2 4 1 5 3
    run_valid_test "5 nums - with negatives" -2 5 -1 3 0
	run_valid_test "5 nums - one misplaced" 1 2 5 3 4
	run_valid_test "5 nums - all negative" -5 -1 -4 -2 -3
	run_valid_test "5 nums - alternating" 1 -1 2 -2 0

    # ============= DIFFERENT FORMATS =============
    print_section "VALID TESTS - Different Formats"

    run_valid_test "Single string" "5 4 3 2 1"
    run_valid_test "Mixed format 1" "1 2" 3 "4 5"
    run_valid_test "Mixed format 2" "1" "2" "3"
    run_valid_test "Multiple strings" "1 2 3" "4 5 6"
    run_valid_test "Complex mix" "5 4" 3 "2 1"
	run_valid_test "Leading and trailing spaces" "  1 2 3  "

    # ============= NEGATIVE NUMBERS =============
    print_section "VALID TESTS - Negative Numbers"

    run_valid_test "All negatives sorted" -3 -2 -1
    run_valid_test "All negatives reverse" -1 -2 -3
    run_valid_test "Mixed signs 1" -5 0 5
    run_valid_test "Mixed signs 2" 5 -5 0
    run_valid_test "Large negatives" -100 -50 -1
	run_valid_test "All negatives random" -5 -1 -4 -2 -3
	run_valid_test "Alternating signs" -3 2 -1 4 0

    # ============= 10 NUMBERS =============
    print_section "VALID TESTS - 10 Numbers"

    run_valid_test "10 nums - reverse" 10 9 8 7 6 5 4 3 2 1
    run_valid_test "10 nums - sorted" 1 2 3 4 5 6 7 8 9 10
    run_valid_test "10 nums - random" 7 2 9 1 5 3 8 4 10 6
	run_valid_test "10 nums - alternating high low" 10 1 9 2 8 3 7 4 6 5
	run_valid_test "10 nums - negative and positive" -5 3 -2 8 0 -9 4 1 -1 7

    # ============= SPECIAL CASES =============
    print_section "VALID TESTS - Special Cases"

    run_valid_test "Alternating" 1 3 5 7 2 4 6 8
    run_valid_test "Descending then ascending" 5 4 3 6 7 8
    run_valid_test "One out of place" 1 2 5 3 4
	run_valid_test "Ascending then descending" 1 2 3 8 7 6 5 4
	run_valid_test "Two reversed halves" 4 3 2 1 8 7 6 5
	run_valid_test "Nearly sorted - two misplaced" 1 2 3 5 4 7 6 8
	run_valid_test "Rotated sorted sequence" 5 6 7 8 1 2 3 4
	
	# ============= STRATEGY TESTS =============
	print_section "VALID TESTS - Strategies"

	run_valid_test "Simple strategy" --simple 5 4 3 2 1
	run_valid_test "Medium strategy" --medium 5 4 3 2 1
	run_valid_test "Complex strategy" --complex 5 4 3 2 1
	run_valid_test "Adaptive strategy" --adaptive 5 4 3 2 1
	run_valid_test "Simple strategy" --simple 6 5 4 3 2 1
	run_valid_test "Medium strategy" --medium 6 5 4 3 2 1
	run_valid_test "Complex strategy" --complex 6 5 4 3 2 1
	run_valid_test "Adaptive strategy" --adaptive 6 5 4 3 2 1
}

run_error_test_suite()
{
   # ============= EMPTY & WHITESPACE =============
    print_section "ERROR TESTS - Empty & Whitespace"

    run_error_test "Empty string" ""
    run_error_test "Only spaces" "   "
    run_error_test "Only tabs" $'\t'
    run_error_test "Empty with valid numbers" 1 2 3 ""
    run_error_test "Leading empty argument" "" 1 2 3
    run_error_test "Middle empty argument" 1 "" 2 3
    run_error_test "Multiple empty strings" "" "" ""
    run_error_test "Only newlines" $'\n\n\n'
    run_error_test "Only mixed whitespace" $' \t\n \t '
    run_error_test "Multiple whitespace arguments" " " "  " $'\t'
    run_error_test "Whitespace between arguments" "1" " " "2" " " "3"

    # ============= INVALID CHARACTERS =============
    print_section "ERROR TESTS - Invalid Characters"

    run_error_test "Letter in middle" 1 2 a 3
    run_error_test "Letter at end" 1 2 3a
    run_error_test "Letter at start" a1 2 3
    run_error_test "Only letters" abc def
    run_error_test "Special characters" 1 2 @ 3
    run_error_test "Plus attached to number" 1 2 3+4
    run_error_test "Minus attached to number" 1 2 3-4
    run_error_test "Letter inside number" 123abc456
    run_error_test "Letters around number" a123b
    run_error_test "Special character inside number" 12@34
    run_error_test "Dot inside number" 12.34
    run_error_test "Comma inside number" 12,34
    run_error_test "Slash inside number" 12/34
    run_error_test "Underscore inside number" 12_34
    run_error_test "Colon inside number" 12:34
    run_error_test "Semicolon inside number" 12\;34
    run_error_test "Backslash inside number" '12\34'
    run_error_test "Quote inside number" "12'34"
    run_error_test "Double quote inside number" '12"34'
    run_error_test "Unicode character" 12é34
    run_error_test "Emoji inside number" '12😀34'

    # ============= INVALID SIGNS =============
    print_section "ERROR TESTS - Invalid Signs"

    run_error_test "Only plus sign" +
    run_error_test "Only minus sign" -
    run_error_test "Double plus" ++
    run_error_test "Double minus" --
    run_error_test "Plus minus" +-
    run_error_test "Minus plus" -+
    run_error_test "Double sign in number" 1 2 --3
    run_error_test "Plus at end" 42+
    run_error_test "Minus at end" 42-
    run_error_test "Triple plus" +++
    run_error_test "Triple minus" ---
    run_error_test "Triple mixed signs" ++-
    run_error_test "Sign in middle" 12+34
    run_error_test "Sign between numbers" 1 + 2
    run_error_test "Sign after whitespace" "  + 42"
    run_error_test "Sign before whitespace" "+ 42"
    run_error_test "Multiple signs in sequence" 1 ++2 3
    run_error_test "Sign after valid number" 1 2 + 3
    run_error_test "Repeated signs at end" 42++
    run_error_test "Repeated signs at start" --42

    # ============= INT BOUNDARIES =============
    print_section "ERROR TESTS - Integer Overflow (INT_MAX/MIN)"

    run_error_test "INT_MAX + 1"                  2147483648
    run_error_test "INT_MIN - 1"                  -2147483649
    run_error_test "INT_MAX + 1 with valid"       1 2147483648
    run_error_test "INT_MIN - 1 with valid"       -2147483649 1
    run_error_test "Multiple overflow"            9999999999 8888888888
    run_error_test "+INT_MAX + 1"                 +2147483648
    run_error_test "INT_MAX + 2"                  2147483649
    run_error_test "INT_MIN - 2"                  -2147483650
    run_error_test "INT_MAX + 10"                 2147483657
    run_error_test "INT_MIN - 10"                 -2147483658
    run_error_test "Positive overflow with zeros" 0002147483648
    run_error_test "Negative overflow with zeros" -0002147483649
    run_error_test "Positive overflow with plus"  +2147483648
    run_error_test "Overflow after valid numbers" 1 2 3 2147483648
    run_error_test "Overflow before valid numbers" 2147483648 1 2 3
    run_error_test "Overflow between valid numbers" 1 2 2147483648 3
    run_error_test "Mixed positive and negative overflow" 2147483648 -2147483649
    run_error_test "Positive overflow with negative sign" -2147483649

    # ============= LONG LONG BOUNDARIES =============
    print_section "ERROR TESTS - Long Long Boundaries"

    run_error_test "LLONG_MAX" 9223372036854775807
    run_error_test "LLONG_MAX + 1" 9223372036854775808
    run_error_test "LLONG_MIN" -9223372036854775808
    run_error_test "LLONG_MIN - 1" -9223372036854775809
    run_error_test "Double LLONG_MAX" 18446744073709551615
    run_error_test "Beyond LLONG x2" 99999999999999999999
    run_error_test "20 digits positive" 12345678901234567890
    run_error_test "20 digits negative" -12345678901234567890
    run_error_test "Extreme overflow" 999999999999999999999999999999
    run_error_test "LLONG_MAX + 2" 9223372036854775809
    run_error_test "LLONG_MIN - 2" -9223372036854775810
    run_error_test "Positive 30 digits" 123456789012345678901234567890
    run_error_test "Negative 30 digits" -123456789012345678901234567890
    run_error_test "100 digits positive" "$(printf '9%.0s' {1..100})"
    run_error_test "100 digits negative" "-$(printf '9%.0s' {1..100})"
    run_error_test "Leading zeros before overflow" 00000000009223372036854775808
    run_error_test "Overflow with plus sign" +9223372036854775808

    # ============= INVALID NUMBER FORMATS =============
    print_section "ERROR TESTS - Invalid Number Formats"

    run_error_test "Large positive" 999999999999
    run_error_test "Large negative" -999999999999
    run_error_test "Scientific notation attempt" 1e10
    run_error_test "Hex attempt" 0x7FFFFFFF
    run_error_test "Binary attempt" 0b1111
    run_error_test "Octal attempt" 07777777777
    run_error_test "Hex with lowercase prefix" 0xff
    run_error_test "Hex with uppercase prefix" 0XFF
    run_error_test "Binary with uppercase prefix" 0B1010
    run_error_test "Floating point" 3.14159
    run_error_test "Negative floating point" -3.14159
    run_error_test "Exponent notation uppercase" 1E10
    run_error_test "Exponent notation negative" 1e-10
    run_error_test "Infinity" Infinity
    run_error_test "NaN" NaN
    run_error_test "Unsigned suffix" 42u
    run_error_test "Long suffix" 42L

    # ============= DUPLICATES =============
    print_section "ERROR TESTS - Duplicates"

    run_error_test "Simple duplicate" 1 2 3 2
    run_error_test "Adjacent duplicates" 5 5
    run_error_test "Three duplicates" 42 42 42
    run_error_test "Duplicate across args" "1 2" "2 3"
    run_error_test "Zero duplicates" 0 0
    run_error_test "Negative duplicates" -5 -5
    run_error_test "Many duplicates" 1 2 3 4 5 3
    run_error_test "Duplicate at start" 1 1 2 3
    run_error_test "Duplicate at end" 1 2 3 3
    run_error_test "Duplicate in the middle" 1 2 2 3
    run_error_test "Multiple duplicate pairs" 1 2 3 1 2 3
    run_error_test "Multiple repeated values" 1 1 2 2 3 3
    run_error_test "Duplicate across mixed arguments" "1 2 3" "3 4 5"
    run_error_test "Duplicate with negative values" -5 0 5 -5
    run_error_test "Duplicate with INT_MIN" -2147483648 0 -2147483648
    run_error_test "Duplicate with INT_MAX" 2147483647 0 2147483647
    run_error_test "Duplicate zero across arguments" "1 0" "0 2"
}

run_permutation_test_suite()
{
    PERM_COUNT=0
    PERM_ERRORS=0
    PERM_TOTAL_OPS=0
    PERM_MIN_OPS=0
    PERM_MAX_OPS=0
	PERM_OPS_COUNT=0

    run_permutation_tests 3
    run_permutation_tests 4
    run_permutation_tests 5
    #run_permutation_tests 6
}

run_performance_test_suite()
{
	perf_test 50
	perf_test 50 --simple Simple
	perf_test 50 --medium Medium
	perf_test 50 --complex Complex
	perf_test 50 --adaptive Adaptive
	perf_test 100
	perf_test 100 --simple Simple
	perf_test 100 --medium Medium
	perf_test 100 --complex Complex
	perf_test 100 --adaptive Adaptive
	perf_test 500
	perf_test 500 --simple Simple
	perf_test 500 --medium Medium
	perf_test 500 --complex Complex
	perf_test 500 --adaptive Adaptive
}

run_benchmark_test_suite()
{
    BENCHMARK_RESULTS=()

    print_section "BENCHMARK TESTS"

    prepare_benchmark_inputs || return 1

    print_section "BENCHMARK - 100 ELEMENTS"

    benchmark_test 100
    benchmark_test 100 --simple Simple
    benchmark_test 100 --medium Medium
    benchmark_test 100 --complex Complex
    benchmark_test 100 --adaptive Adaptive

    print_section "BENCHMARK - 500 ELEMENTS"

    benchmark_test 500
    benchmark_test 500 --simple Simple
    benchmark_test 500 --medium Medium
    benchmark_test 500 --complex Complex
    benchmark_test 500 --adaptive Adaptive

    print_benchmark_summary 100
    print_benchmark_summary 500
}

# ─── Standard mode ───────────────────────────
if [ "$CUSTOM_SIZE" -eq 0 ]; then
    if [ "$RUN_ALL_TESTS" -eq 1 ] || [ "$RUN_ERROR_TESTS" -eq 1 ]; then
        run_error_test_suite
    fi

    if [ "$RUN_ALL_TESTS" -eq 1 ] || [ "$RUN_VALID_TESTS" -eq 1 ]; then
        run_valid_test_suite
    fi

    if [ "$RUN_ALL_TESTS" -eq 1 ] || [ "$RUN_PERMUTATION_TESTS" -eq 1 ]; then
        run_permutation_test_suite
    fi

    if [ "$RUN_ALL_TESTS" -eq 1 ] || [ "$RUN_PERFORMANCE_TESTS" -eq 1 ]; then
        run_performance_test_suite
    fi

    if [ "$RUN_ALL_TESTS" -eq 1 ] || [ "$RUN_BENCHMARK_TESTS" -eq 1 ]; then
        run_benchmark_test_suite
    fi
fi

# Custom performance test
if [ "$CUSTOM_SIZE" -gt 0 ]; then
    case "$CUSTOM_STRATEGY" in
        --simple)
            method_name="Simple"
            ;;
        --medium)
            method_name="Medium"
            ;;
        --complex)
            method_name="Complex"
            ;;
        *)
            method_name="Default"
            ;;
    esac

    perf_test "$CUSTOM_SIZE" "$CUSTOM_STRATEGY" "$method_name" "$CUSTOM_COUNT" "$CUSTOM_DISORDER"
fi

print_summary