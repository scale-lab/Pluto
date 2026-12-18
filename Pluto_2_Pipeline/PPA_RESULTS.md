# Pluto 2.0 — PPA Evaluation Report

## 1. Methodology

A total of 52 repaired benchmarks were evaluated using the following tools:

- **LLM:** Generate RTL implementations from the original and repaired specifications.
- **Yosys:** Synthesize RTL, optimize logic, perform technology mapping, and extract area and gate count.
- **OpenSTA:** Estimate critical path delay and power consumption.
- **EQY:** Formally verify behavioral equivalence between V1 and V2 generated RTL using SAT and SMT-based verification strategies adapted from Max's methodology.

V1 represents the original Pluto specifications, while V2 represents the repaired Pluto 2.0 specifications.

The evaluation uses the original Pluto synthesis infrastructure and the SkyWater 130 nm standard-cell library.

### PPA Comparison Requirements

A benchmark pair must satisfy all four requirements to qualify for direct PPA comparison:

1. **Proved equivalence:** EQY successfully establishes behavioral equivalence between V1 and V2.
2. **Matching interfaces:** Both designs have identical port names, directions, and widths.
3. **Matching parameter defaults:** Both designs use identical default parameter configurations.
4. **Complete PPA measurements:** Both designs produce valid area, delay, and total power measurements.

Proved equivalence alone does not guarantee PPA comparability. For example, two functionally equivalent designs may be excluded if timing analysis fails for either implementation or if their default parameter configurations differ.

These requirements ensure that PPA differences are measured between functionally equivalent designs with consistent interfaces and configurations.

## 2. Synthesis and PPA Measurement Results

| Metric | V1 | V2 |
| --- | ---: | ---: |
| Total benchmarks | 52 | 52 |
| Complete PPA measurements | 44 | 48 |
| Incomplete PPA measurements | 7 | 4 |
| Synthesis not performed | 1 | 0 |
| PPA measurement success rate | 84.62% | 92.31% |

**Overall improvement: +7.69 percentage points.**

A total of 44 benchmarks produced complete PPA measurements for both versions.

Incomplete measurements resulted from missing or invalid synthesis and analysis metrics. In some cases, area and power were successfully obtained, but delay was unavailable. Therefore, incomplete PPA measurements do not necessarily indicate synthesis failure.

The increased measurement success rate suggests that repaired specifications may improve the reliability of the RTL generation, synthesis, and analysis workflow.

## 3. Functional Equivalence Results

| Equivalence Status | Benchmarks | Percentage |
| --- | ---: | ---: |
| Proved equivalent | 17 | 32.69% |
| Interface mismatch | 15 | 28.85% |
| Inconclusive | 8 | 15.38% |
| Tool error | 7 | 13.46% |
| Timeout | 2 | 3.85% |
| RTL syntax error | 2 | 3.85% |
| Not run | 1 | 1.92% |
| **Total** | **52** | **100%** |

### Equivalence vs. PPA Comparability

| Evaluation Criterion | Benchmarks | Percentage of Total |
| --- | ---: | ---: |
| Total evaluated | 52 | 100% |
| Complete PPA measurements for both versions | 44 | 84.62% |
| Proved equivalent | 17 | 32.69% |
| Eligible for direct PPA comparison | 13 | 25.00% |

Four of the 17 equivalent benchmarks failed at least one additional PPA comparison requirement.

Interface mismatch was the largest obstacle to equivalence verification. However, specification repair may intentionally correct interface definitions or functional requirements. Therefore, failure to establish equivalence does not necessarily indicate an unsuccessful specification repair.

Additionally, inconclusive results, tool errors, and timeouts do not establish functional inequivalence.

The equivalence check establishes whether V1 and V2 generated RTL exhibit equivalent behavior. It does not independently establish whether either implementation correctly represents the intended benchmark functionality.

## 4. PPA Comparison Results

The following results are calculated across the 13 comparable benchmark pairs.

**Improvement (%) = 100 × (V1 − V2) / V1**

Positive percentages indicate improvement, while negative percentages indicate deterioration. Lower area, delay, power, and gate count are treated as improvements.

| Metric | Mean Improvement | Median Improvement | Improved | Unchanged | Worsened |
| --- | ---: | ---: | ---: | ---: | ---: |
| Area | −0.97% | 0% | 4 | 6 | 3 |
| Delay | +4.97% | 0% | 5 | 5 | 3 |
| Total power | −17.02% | 0% | 4 | 6 | 3 |
| Gate count | −1.07% | 0% | 5 | 7 | 1 |

### Key Observations

- **Performance:** Average delay decreased by approximately 5%.
- **Area:** Average area increased by approximately 1%.
- **Power:** Average power increased by approximately 17%, representing the largest regression.
- **Gate count:** Average gate count increased by approximately 1%.
- **Distribution:** More benchmarks improved than worsened across every metric. However, the magnitude of individual regressions outweighed improvements in area, power, and gate count.
- **Median:** All four metrics had zero median improvement, indicating that many repairs produced no measurable change in hardware efficiency.

The results demonstrate that specification repair does not necessarily lead to improved PPA. Changes in specification clarity and completeness can influence the implementation choices made by the LLM, resulting in either improvements or regressions in hardware efficiency.

## 5. Conclusion

Specification repair was associated with an increase in complete PPA measurement success from 84.62% to 92.31%, corresponding to an improvement of 7.69 percentage points.

Among comparable designs, repaired specifications achieved an average delay improvement of approximately 5%, relatively stable area and gate count, and increased average power consumption. However, the results do not establish consistent overall PPA improvement.

The primary objective of Pluto 2.0 is to improve specification correctness, clarity, and completeness rather than directly optimize hardware. The results provide preliminary evidence that specification repair may improve the reliability of the RTL-to-PPA workflow while maintaining similar hardware characteristics in many cases.

Given the limited number of comparable benchmarks and variability in RTL generation, these findings should be interpreted as preliminary rather than conclusive evidence of the impact of specification repair on PPA.
