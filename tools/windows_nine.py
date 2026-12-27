"""Stage 9 Windows x64 release and isolated acceptance. Run without -O.
Examples: python tools/windows_nine.py build
          python tools/windows_nine.py zip
          python tools/windows_nine.py mount --full
          python tools/windows_nine.py mount --display nine_sights nine_atlas
          python tools/windows_nine.py native

Pass the same --candidate NAME to each step to use a separate build
under ForestRPG-Win64-9/candidates/NAME without changing the live ZIP.
"""
import argparse
import re
import sys

import pack_seven as pack

def main():
    if not __debug__:
        raise RuntimeError('Run Python with assertions enabled')
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('task',choices=['build','stage','zip','mount','native'])
    parser.add_argument('tests',nargs='*')
    parser.add_argument('--display',action='store_true')
    parser.add_argument('--full',action='store_true')
    parser.add_argument('--candidate',default='')
    opts=parser.parse_intermixed_args()
    if not all(re.fullmatch('[A-Za-z0-9_]+',key) for key in opts.tests):
        parser.error('Expected test names')
    if (opts.display or opts.full) and opts.task!='mount':
        parser.error('Only mount accepts --display or --full')
    pack.target(9,opts.candidate)
    if opts.task=='stage':pack.stage()
    elif opts.task=='build':pack.build()
    elif opts.task=='zip':pack.package()
    elif opts.task=='mount':
        import check_pack_seven as probe
        sys.path.insert(0,str(pack.SRC/'checks'))
        import nine
        cases=opts.tests or ['matte','nine_walk','nine_atlas','nine_saves','nine_landings','eight_journey']
        probe.mounted(nine.FULL if opts.full else cases,opts.display)
    else:
        from native_nine import run
        run(opts.tests)

if __name__=='__main__':main()
