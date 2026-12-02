#!/usr/bin/env python3

import argparse
import subprocess
import os

def parse_args():
    parser = argparse.ArgumentParser(
        description="Get CPU stats for a process for MRTG"
    )

    parser.add_argument(
        "filesystems",
        nargs=argparse.REMAINDER
    )

    return parser.parse_args()


def main():
    args = parse_args()

    env = os.environ.copy()
    env["LANG"] = "C"

    cmd = ["df", *args.filesystems]

    process = subprocess.Popen(
        cmd,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        text=True,
        env=env,
    )

    output_lines = 0

    # helper constants - indexes in output
    I_use = 4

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
        print(values[I_use].rstrip('%'))
        output_lines += 1
        if output_lines >= 2:
            # max 2 filesystems - MRTG limitation
            break
    
    while output_lines < 2:
        print("100")
        output_lines += 1
    print("")
    print("")

    return_code = process.wait()

    if return_code != 0:
        raise RuntimeError(f"Command failed with exit code {return_code}")

if __name__ == "__main__":
    main()
