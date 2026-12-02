#!/usr/bin/env python3

import argparse
import subprocess
import os
import json


def parse_args():
    parser = argparse.ArgumentParser(
        description="Get interface stats for MRTG"
    )

    parser.add_argument(
        "ifname",
        help="interface name",
    )

    return parser.parse_args()

def main():
    args = parse_args()

    env = os.environ.copy()
    env["LANG"] = "C"
    cmd = ["ip", "-s", "--json", "li", "ls","dev", args.ifname]

    process = subprocess.Popen(
        cmd,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        text=True,
        env=env,
    )

    for line in process.stdout:
        data = json.loads(line)

    interface = data[0]
    print(interface['stats64']['rx']['bytes'])
    print(interface['stats64']['tx']['bytes'])
    print("")
    print("")

    return_code = process.wait()

    if return_code != 0:
        raise RuntimeError(f"Command failed with exit code {return_code}")

if __name__ == "__main__":
    main()
