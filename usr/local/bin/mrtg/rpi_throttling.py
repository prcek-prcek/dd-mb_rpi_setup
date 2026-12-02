#!/usr/bin/env python3

import argparse
import subprocess
import os
import tempfile


# text used for pretty output
pretty_text = {
    "voltage": "Under-voltage detected",
    "freq": "Arm frequency capped",
    "throttle": "Currently throttled",
    "temp": "Soft temperature limit active",

    "voltage_h": "Under-voltage has occurred",
    "freq_h": "Arm frequency capping has occurred",
    "throttle_h": "Throttling has occurred",
    "temp_h": "Soft temperature limit has occurred",
    }

def parse_args():
    parser = argparse.ArgumentParser(
        description="Get RPi throttling state using vcgencmd"
    )

    parser.add_argument(
        "thr_type1",
        help="voltage|temp|throttle|freq|none|human",
    )
    parser.add_argument(
        "thr_type2",
        help="voltage|temp|throttle|freq|none",
    )
#    parser.add_argument(
#        "--cache-file",
#        help="path to file used as a cache",
#    )
#    parser.add_argument(
#        "--cache-limit",
#        help="how_long_is_cache_valid",
#    )

    return parser.parse_args()

def get_throtting():
    def bit_to_value(bits, index):
        if bits == 0:
            return 0
        pattern = 1<<index
        if (bits & pattern) == 0:
            return 0
        return 1

    
    env = os.environ.copy()
    env["LANG"] = "C"
    cmd = ["vcgencmd","get_throttled"]
    
    process = subprocess.Popen(
        cmd,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        text=True,
        env=env,
    )
    for line_number, line in enumerate(process.stdout):

        # print(line)
        line = line.rstrip("\n")
        fields = line.split("=")
        # print(fields)
        # process line
        if fields[0] == "throttled":
            # OK, we've got expected output
            # split bits into dict
            bits = int(fields[1], base=0)
            return {
                    "voltage": bit_to_value(bits, 0),
                    "voltage_h": bit_to_value(bits, 16),
                    "freq": bit_to_value(bits, 1),
                    "freq_h": bit_to_value(bits, 17),
                    "throttle": bit_to_value(bits, 2),
                    "throttle_h": bit_to_value(bits, 18),
                    "temp": bit_to_value(bits, 3),
                    "temp_h": bit_to_value(bits, 19),
                    }
        else:
            # something is wrong
            raise RuntimeError(f"Command {cmd} produced unexpected output {line}")

    return_code = process.wait()

    if return_code != 0:
        raise RuntimeError(f"Command failed with exit code {return_code}")




def main():
    args = parse_args()

    data = get_throtting()
    if args.thr_type1 == "human":
        for key,value in data.items():
            print(f"{value}  {pretty_text[key]}")
        return
    if args.thr_type2 == "none":
        data1 = 0
    else:
        data1 = data[args.thr_type1]
    if args.thr_type2 == "none":
        data2 = 0
    else:
        data2 = data[args.thr_type2]
    print(data1)
    print(data2)
    print("")
    print("")
    

if __name__ == "__main__":
    main()
