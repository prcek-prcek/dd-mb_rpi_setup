#!/usr/bin/env python3

import argparse
import subprocess
import os

def parse_args():
    parser = argparse.ArgumentParser(
        description="Get system memory and swap percentages for MRTG"
    )

#    parser.add_argument(
#        "process_name_pattern",
#        help="A Regexp pattern matching process' name (whole name has to match us .* etc for your advantage",
#    )
#    parser.add_argument(
#        "--mem",
#        help="report memory percentage",
#        action="store_true",
#    )

    return parser.parse_args()

def main():
    args = parse_args()

    env = os.environ.copy()
    env["LANG"] = "C"

    cmd = ["free","-b"]

    process = subprocess.Popen(
        cmd,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        text=True,
        env=env,
    )

    mem_used_percentage = "UNKNOWN"
    swap_used_percentage = "UNKNOWN"

    # helper constants - indexes in output
    I_mem_total = 1
    I_mem_available = 6
    I_swap_total = 1
    I_swap_used = 2
    I_swap_free = 3

    # Skip first N lines
    skip_lines = 1

    for line_number, line in enumerate(process.stdout):
        # print(line)
        if line_number < skip_lines:
            continue

        line = line.rstrip("\n")
        values = line.split()
        # print(values)
        # process line
        if line_number == 1:
            # memory
            mem_total = int(values[I_mem_total])
            mem_available = int(values[I_mem_available])
            mem_occupied = mem_total - mem_available
            mem_used_percentage = 100*mem_occupied/mem_total
        elif line_number == 2:
            #swap
            swap_used_percentage = 100*int(values[I_swap_used])/int(values[I_swap_total])


    print(mem_used_percentage)
    print(swap_used_percentage)
    print("")
    print("")

    return_code = process.wait()

    if return_code != 0:
        raise RuntimeError(f"Command failed with exit code {return_code}")

if __name__ == "__main__":
    main()
