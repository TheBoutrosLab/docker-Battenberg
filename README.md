# docker-Battenberg
Boutros Lab Docker image for Battenberg.

This image installs Battenberg `2.2.9` and rewrites the bundled `battenberg_wgs.R` resource paths to match the Boutros Lab cluster layout.

The published container image is available at `ghcr.io/theboutroslab/battenberg`.

# Version
| Tool | Version |
|------|---------|
| Battenberg | 3.0.0 |
| R | 4.4.1 |
| HTSlib | 1.16 |
| alleleCount | 4.3.0 |
| IMPUTE2 | 2.3.2 |
| ASCAT | 3.1.3 |

---

## Discussions

- [Issue tracker](https://github.com/TheBoutrosLab/docker-Battenberg/issues) to report errors and enhancement ideas.
- Discussions can take place in [docker-Battenberg Discussions](https://github.com/TheBoutrosLab/docker-Battenberg/discussions).
- [docker-Battenberg pull requests](https://github.com/TheBoutrosLab/docker-Battenberg/pulls) are also open for discussion.

---

## Contributors

Please see the list of [Contributors](https://github.com/TheBoutrosLab/docker-Battenberg/graphs/contributors) at GitHub.

---

## References

1. [Battenberg GitHub repository](https://github.com/Wedge-lab/battenberg)
2. [ASCAT GitHub repository](https://github.com/VanLoo-lab/ascat)
3. Nik-Zainal S, Van Loo P, Wedge DC, Alexandrov LB, Greenman CD, Lau KW, Raine K, Jones D, Marshall J, Ramakrishna M, Shlien A, Cooke SL, Hinton J, Menzies A, Stebbings LA, Leroy C, Jia M, Rance R, Mudie LJ, Gamble SJ, Stephens PJ, McLaren S, Tarpey PS, Papaemmanuil E, Davies HR, Varela I, McBride DJ, Bignell GR, Leung K, Butler AP, Teague JW, Martin S, Jönsson G, Mariani O, Boyault S, Miron P, Fatima A, Langerød A, Aparicio SA, Tutt A, Sieuwerts AM, Borg Å, Thomas G, Salomon AV, Richardson AL, Børresen-Dale AL, Futreal PA, Stratton MR, Campbell PJ; Breast Cancer Working Group of the International Cancer Genome Consortium. The life history of 21 breast cancers. Cell. 2012 May 25;149(5):994-1007. doi: 10.1016/j.cell.2012.04.023. Epub 2012 May 17. Erratum in: Cell. 2015 Aug 13;162(4):924. PMID: 22608083; PMCID: PMC3428864.

---

## License

Author: Yash Patel

`docker-Battenberg` is licensed under the GNU General Public License version 2. See the file LICENSE for the terms of the GNU GPL license.

`docker-Battenberg` provides a Docker image for Battenberg with Boutros Lab reference path defaults.

Copyright (C) 2021-2025 University of California Los Angeles ("Boutros Lab")
Copyright (C) 2026 Sanford Burnham Prebys Medical Discovery Institute ("Boutros Lab")

This program is free software; you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation; either version 2 of the License, or (at your option) any later version.

This program is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU General Public License for more details.
