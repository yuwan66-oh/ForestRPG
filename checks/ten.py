"""Stage 10 uses its own imports, profiles, screenshots and test reports."""
import os
from nine import runner, FULL as LEGACY

runner.STAGE = "ten"
runner.WORK = runner.ROOT.parent / "ForestRPG-10-work"
runner.QA = runner.WORK / ("clean" if os.getenv("TEN_CLEAN") == "1" else "live")
runner.RESULTS = runner.ROOT / "checks/ten"
FULL = runner.FULL = LEGACY + "ten_people ten_route ten_steps ten_errands ten_chambers ten_collect ten_rules ten_ray ten_retry ten_lamps ten_table ten_street ten_shelves ten_archive ten_journey ten_cover ten_promenade ten_ensemble".split()

if __name__ == "__main__":
    runner.main()
