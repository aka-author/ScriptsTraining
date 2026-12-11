import os
import sys
from pathlib import Path

input_dir = Path(sys.argv[1]).resolve()
for name in sorted(os.listdir(input_dir)):
    print(name)