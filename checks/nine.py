"""Isolated stage 9 project, imports and user profile. Run with --help."""
import os
import seven as runner

runner.STAGE = 'nine'
runner.WORK = runner.ROOT.parent / 'ForestRPG-9-work'
runner.QA = runner.WORK / ('clean' if os.getenv('NINE_CLEAN') == '1' else 'live')
runner.RESULTS = runner.ROOT / 'checks/nine'

runner.FULL = runner.FULL + (
    'interactions warm eight_growth eight_tree eight_skills eight_forge eight_hunts eight_balance '
    'eight_tower eight_guides eight_bank eight_arrivals eight_pace eight_journey eight_receipts '
    'nine_rig nine_survey nine_sights nine_veil nine_landings nine_atlas nine_saves nine_paths nine_walk'
).split()
FULL = runner.FULL

if __name__ == '__main__':
    runner.main()
