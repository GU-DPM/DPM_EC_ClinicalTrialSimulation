# DPM_EC_ClinicalTrialSimulation
## Clinical Trail App
**Background:**
Dynamic Precision Medicine (DPM) is a therapeutic strategy that reframes cancer
treatment to maximize long-term survival by proactively managing tumor evolution
(Beckman et al., 2012). It provides a data-driven method for planning optimal therapy
sequences for individual patients. A key breakthrough is the Evolutionary Classifier
(EC), a novel predictive biomarker that identifies patients who will derive substantial
benefit from DPM, enabling a new biomarker-stratified clinical trial design (McCoy et al.,
2025). Further, a novel biomarker-stratified randomized clinical trial design for robust
evaluation of DPM is in review (Parashar et al., 2025).

**Problem statement:**
Conventional clinical trials for targeted therapies often fail to deliver durable responses
due to the inevitable evolution of drug resistance. This leads to costly late-stage failures
and limits long-term patient survival. We address this critical need for a strategic
framework that proactively manages tumor evolution to increase the probability of trial
success and demonstrate superior, long-term outcomes.

**Methods:**
We developed a user-friendly R Shiny app to simulate DPM clinical trials based on a
large in silico patient database. The tool allows users to vary key parameters—including
sample size, trial design, and EC definitions—to evaluate trial performance. Outputs
include simulated hazard ratios, statistical power, and Kaplan-Meier curves, providing a
platform for both statisticians and clinicians to explore DPM-based designs.

**Key findings:**
Simulations of 200-subject, 3-year trials demonstrated high statistical power, with over
79% of trials achieving >80% power across various designs. In the recommended
biomarker-stratified design, DPM achieved an average hazard ratio for overall survival
of 0.45 (95% CI: 0.28, 0.64) versus the current standard in the predicted DPM-benefit
group.

**Implications/importance:**
Our findings demonstrate DPM offers a transformative approach for Novartis's oncology
pipeline. The potential for a hazard ratio of 0.45 represents a profound improvement
over the standard of care and provides a compelling rationale for using later-line agents
earlier, expanding market potential. Critically, the Evolutionary Classifier (EC) enables
the enrichment of trial populations, facilitating smaller, faster, and more powerful pivotal
trials. This de-risks development and accelerates the path to approval. The R Shiny
application serves as a powerful decision-support tool for Novartis teams to simulate
and optimize DPM-based trial designs, maximizing asset value and competitive
differentiation.

## Running App
To run this R Shiny app, please download the entirety of this folder and maintain the same file structure.

App.R: This is the R code that runs the actual R Shiny app. To open the app in Rstudio, open this R file and click “Run App” in the top right corner of the code window.


Data: This folder contains the data required to run the simulations in the app. The user should not need to work directly with this data, it just needs to be stored in this file structure so that the app can find the data.

www: This folder contains static images that are displayed at various points in the app. The user should not need to work directly with these images, they just need to be stored in this file structure so that the app can find the images.
