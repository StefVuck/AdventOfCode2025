#!/bin/bash
# Run all Advent of Code solutions

set -e

echo "Running all Advent of Code solutions..."
echo "========================================"
echo

# Day 1
echo "=== Day 1 ==="
if [ -f day1 ] && [ -f day1.txt ]; then
    echo "Part 1:"
    ./day1 day1.txt
    echo
fi

if [ -f day1pt2 ] && [ -f day1.txt ]; then
    echo "Part 2:"
    ./day1pt2 day1.txt
    echo
fi

# Day 2
echo "=== Day 2 ==="
if [ -f day2 ] && [ -f day2.txt ]; then
    echo "Part 1:"
    ./day2 day2.txt
    echo
fi

if [ -f day2pt2 ] && [ -f day2.txt ]; then
    echo "Part 2:"
    ./day2pt2 day2.txt
    echo
fi

# Day 3
echo "=== Day 3 ==="
if [ -f day3 ] && [ -f day3.txt ]; then
    echo "Part 1:"
    ./day3 day3.txt
    echo
fi

if [ -f day3pt2 ] && [ -f day3.txt ]; then
    echo "Part 2:"
    ./day3pt2 day3.txt
    echo
fi

# Day 4
echo "=== Day 4 ==="
if [ -f day4 ] && [ -f day4.txt ]; then
    echo "Part 1:"
    ./day4 day4.txt
    echo
fi

if [ -f day4pt2 ] && [ -f day4.txt ]; then
    echo "Part 2:"
    ./day4pt2 day4.txt
    echo
fi

# Day 5
echo "=== Day 5 ==="
if [ -f day5 ] && [ -f day5.txt ]; then
    echo "Part 1:"
    ./day5 day5.txt
    echo
fi

if [ -f day5pt2 ] && [ -f day5.txt ]; then
    echo "Part 2:"
    ./day5pt2 day5.txt
    echo
fi

# Day 6 - skipped (done in Python on different computer)
echo "=== Day 6 ==="
echo "(Completed in Python on a different computer)"
echo

# Day 7
echo "=== Day 7 ==="
if [ -f day7 ] && [ -f day7.txt ]; then
    echo "Part 1:"
    ./day7 day7.txt
    echo
fi

if [ -f day7pt2 ] && [ -f day7.txt ]; then
    echo "Part 2:"
    ./day7pt2 day7.txt
    echo
fi

# Day 8
echo "=== Day 8 ==="
if [ -f day8 ] && [ -f day8.txt ]; then
    echo "Part 1:"
    ./day8 day8.txt
    echo
fi

if [ -f day8pt2 ] && [ -f day8.txt ]; then
    echo "Part 2:"
    ./day8pt2 day8.txt
    echo
fi

# Day 9 - skipped (not in repo)

# Day 10
echo "=== Day 10 ==="
if [ -f day10 ] && [ -f day10.txt ]; then
    echo "Part 1:"
    cat day10.txt | ./day10
    echo
fi

if [ -f day10pt2 ] && [ -f day10.txt ]; then
    echo "Part 2:"
    cat day10.txt | ./day10pt2
    echo
fi

# Day 11
echo "=== Day 11 ==="
if [ -f day11 ] && [ -f day11.txt ]; then
    echo "Part 1:"
    ./day11 day11.txt
    echo
fi

if [ -f day11pt2 ] && [ -f day11.txt ]; then
    echo "Part 2:"
    ./day11pt2 day11.txt
    echo
fi

# Day 12
echo "=== Day 12 ==="
if [ -f day12 ] && [ -f day12.txt ]; then
    echo "Part 1:"
    ./day12 day12.txt
    echo
fi

echo "========================================"
echo "All solutions completed!"
