#!/usr/bin/env python3

import argparse
import subprocess
import re
import os


def parse_args():
    parser = argparse.ArgumentParser(
        description="Get CPU stats for a process for MRTG"
    )

    parser.add_argument(
        "process_name_pattern",
        help="A Regexp pattern matching process' name (whole name has to match us .* etc for your advantage",
    )
    parser.add_argument(
        "--mem",
        help="report memory percentage",
        action="store_true",
    )

    return parser.parse_args()

def main():
    args = parse_args()

    env = os.environ.copy()
    env["LANG"] = "C"

    cmd = ["pidstat", "-p", "ALL", "-u", "-t","-G", args.process_name_pattern]
    if args.mem:
        cmd = ["pidstat", "-p", "ALL", "-r", "-G", args.process_name_pattern,]

    process = subprocess.Popen(
        cmd,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        text=True,
        env=env,
    )

    # helper constants - indexes in output
    I_process = 9
    I_cpuload = 7
    I_wait = 6
    I_mem = 7


    # variables to hold computation results
    samples = 0
    a_data = 0
    b_data = 0

    a_index = I_cpuload
    b_index = I_wait
    if args.mem:
        a_index = I_mem

    # Skip first N lines
    skip_lines = 3

    for line_number, line in enumerate(process.stdout):
        # print(line)
        if line_number < skip_lines:
            continue

        line = line.rstrip("\n")
        values = line.split()
        # print(values)
        # process line
        a_data += float(values[a_index])
        if not args.mem:
            b_data += float(values[b_index])
        samples+=1

    if samples > 0:
        if args.mem:
            print(a_data)
            print("100")
        else:
            print(a_data/samples)
            print(b_data/samples)
        print("")
        print("")
    else:
        print("UNKNOWN")
        print("UNKNOWN")
        print("")
        print("")

    return_code = process.wait()

    if return_code != 0:
        raise RuntimeError(f"Command failed with exit code {return_code}")

if __name__ == "__main__":
    main()
