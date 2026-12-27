"""Isolated stage 9 project, imports and user profile. Run with --help."""
import os
import seven as runner

runner.STAGE = 'nine'
runner.WORK = runner.ROOT.parent / 'ForestRPG-9-work'
runner.QA = runner.WORK / ('clean' if os.getenv('NINE_CLEAN') == '1' else 'live')
runner.RESULTS = runner.ROOT / 'checks/nine'

if __name__ == '__main__':
    runner.main()
