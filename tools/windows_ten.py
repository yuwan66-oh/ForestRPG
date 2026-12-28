"""Stage 10 Windows x64 release and isolated acceptance. Run without -O.
Examples: python tools/windows_ten.py build
          python tools/windows_ten.py zip
          python tools/windows_ten.py mount --full
          python tools/windows_ten.py mount --display ten_route ten_chambers ten_ray ten_archive
          python tools/windows_ten.py native

Pass the same --candidate NAME to each step to use a separate build
under ForestRPG-Win64-10/candidates/NAME without changing the live ZIP.
"""
import argparse
import os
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
    pack.target(10,opts.candidate)
    if opts.task=='stage':pack.stage()
    elif opts.task=='build':pack.build()
    elif opts.task=='zip':pack.package()
    elif opts.task=='mount':
        import check_pack_seven as probe
        sys.path.insert(0,str(pack.SRC/'checks'))
        import ten
        cases=opts.tests or ['matte','nine_walk','nine_atlas','nine_saves','nine_landings','seven_trek','eight_journey','ten_journey','ten_lamps','ten_shelves','ten_archive','ten_retry']
        if 'ten_afterword' in cases:
            # Each mounted probe has its own private profile. Continue the
            # unseeded title-to-ending run without editing that source save.
            completed=pack.WORK/'mounted'/'ten_journey'/pack.PROFILE/'journey10_final.cfg'
            if 'ten_journey' not in cases and not completed.is_file():
                parser.error('Run mount ten_journey first')
            os.environ['TEN_FINISHED_ROAD']=str(completed)
        probe.mounted(ten.FULL if opts.full else cases,opts.display)
    else:
        sys.path.insert(0,str(pack.SRC/'checks'))
        from native_ten import run
        run(opts.tests)

if __name__=='__main__':main()
