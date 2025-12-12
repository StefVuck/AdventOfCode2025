import sys
from collections import defaultdict

graph = defaultdict(list)

with open(sys.argv[1]) as f:
    for line in f:
        line = line.strip()
        if not line:
            continue
        src, dests = line.split(": ")
        graph[src].extend(dests.split())

memo = {}


def count_paths(node, has_dac, has_fft):
    if node == "dac":
        has_dac = True
    if node == "fft":
        has_fft = True

    if node == "out":
        return 1 if (has_dac and has_fft) else 0

    state = (node, has_dac, has_fft)
    if state in memo:
        return memo[state]

    total = 0
    for child in graph[node]:
        total += count_paths(child, has_dac, has_fft)

    memo[state] = total
    return total


print(count_paths("svr", False, False))
