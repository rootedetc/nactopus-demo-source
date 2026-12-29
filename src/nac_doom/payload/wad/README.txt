NAC DOOM — WAD & Parking Hook Setup
===================================

No commercial game data (doom.wad / doom2.wad) or stock Peugeot QML files
are bundled in this package.

1. Supply an authorized IWAD (no rebuild required):
   - Official Shareware DOOM (free): /opt/nac-doom/wad/doom1.wad
   - Freedoom Phase 1 (free, open-source): /opt/nac-doom/wad/freedoom1.wad
     (https://freedoom.github.io/)
   - Full DOOM / DOOM II (if you own it): copy as /opt/nac-doom/wad/doom1.wad
     and remove freedoom1.wad if present.

   nac-doom checks doom1.wad first and falls back to freedoom1.wad.

2. Parking interlock (required by default):
   Provide a trusted, fast, nonblocking executable returning exit code 0 only
   for a fresh, confirmed parked state at:
     /opt/nac-doom/system/is-parked
   Missing or failing checks block launch and stop gameplay.

Source code (GPLv2):
- NAC port & Nactopus package: https://github.com/rootedetc/doom-psa-nac
- Upstream engine: https://github.com/ozkl/doomgeneric
