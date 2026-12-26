---
title: Import from GoodLinks
description: Copy your GoodLinks library with the command line.
group: Import
order: 8
---
You need a Mac with GoodLinks 4.1 or later and the
[Atode command line](/projects/atode/download/#cli). GoodLinks must run, and
its API must be on in Settings.

1. Count first. This sends nothing:

   ```sh
   atode import goodlinks --dry-run
   ```

2. Import, and then get the links on this computer:

   ```sh
   atode import goodlinks
   atode sync
   ```

The import copies the address, the title, the times, the star, the tags, the
highlights, and the article text that GoodLinks has. It does not change
GoodLinks. A library of 150,000 links takes about 80 to 90 minutes.

GoodLinks is the only import now. The
[full guide](https://github.com/NakamaDevs/atode/blob/main/docs/cli.md#import-from-goodlinks) has all the options.
