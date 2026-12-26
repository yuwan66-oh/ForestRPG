"""Run Godot campaigns in the v8 sandbox. python checks/eight.py smoke --suite --display title"""
import os
import seven as runner

runner.STAGE = 'eight'
runner.WORK = runner.ROOT.parent / 'ForestRPG-8-work'
runner.QA = runner.WORK / ('clean' if os.getenv('EIGHT_CLEAN') == '1' else 'live')
runner.RESULTS = runner.ROOT / 'checks/eight'
runner.FULL = runner.FULL + ['interactions', 'warm', 'eight_growth', 'eight_tree', 'eight_skills', 'eight_forge', 'eight_hunts', 'eight_balance', 'eight_tower', 'eight_guides', 'eight_bank', 'eight_arrivals', 'eight_pace', 'eight_journey', 'eight_receipts']
from seven import *  # Reuse the same engine, QA mirror and diagnostics as v7.

if __name__ == '__main__':
    runner.main()
