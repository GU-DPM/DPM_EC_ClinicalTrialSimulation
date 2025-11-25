
#This is the main R code for the R Shiny app that will run 
#DPM clinical trial simulations compared to CPM

#To use the app, press "Run App" in the top right corner of the window

#Programmer: Julia Gallini

library(shiny)
library(shinythemes)
library(bslib)
library(data.table)
library(dplyr)
library(survival)
library(ggplot2)
library(survminer)
library(powerSurvEpi)
library(ggpubr)
library(grid)
library(gridExtra)

#bringing in data used for trial simulations
dat<-fread("data/EC_survival_and_params.csv")

#This sections creates the actual user interface of the app and determines 
#user inputs, results displayed, etc.
ui <- navbarPage(
  title = "Dynamic Precision Medicine: Applications in Oncology Trials",
  theme = shinytheme("flatly"), #app color theme
  
  #Read me tab
  tabPanel(
    title="Read Me",
    fluidPage(
      p("Welcome to the RShiny app for Dynamic Precision Medicine (DPM). Please read this page describing the utility of each tab before proceeding."),
      br(),
      h4("DPM Background"),
      p("This section provides background and motivation for the use of DPM 
        over conventional cancer treatments. For those unfamiliar with DPM this is a good place to start."),
      h4("DPM Trial Simulations"),
      p("This section allows users to simulate clinical trials that compare DPM and conventional methods (CPM). 
        Users can specify several parameters including trial design, length of trial,
        and sample size. Kaplan-Meier curves, hazard ratios, power, and other statistics are calculated
        for a trial with the specified parameters. This tab is designed for use by clinical trialists and statisticians."),
      h4("Patient-Level Decision Making"),
      p("This section is targeted at clinicians looking to decide if DPM could benefit an individual patient or not.")
      )
  ),
  
  #DPM background tab
  tabPanel(
    title="DPM Background",
    fluidPage(
      h2("DPM Background"),
      br(),
      h3("Overview"),
      p("Current precision medicine has brought great benefit to patients by 
      matching therapies to molecular subtypes of cancer. But in spite of this benefit, 
      drug resistance eventually develops, making cures elusive. Dynamic Precision Medicine 
      (DPM) is a novel method that reframes 
        the question of cancer treatment from “How can we shrink this tumor 
        today?” to “How can we minimize the development of drug resistance 
        tomorrow?”. Cancerous tumors are complex, heterogeneous ecosystems of 
        competing and evolving subclones. Conventional Precision Medicine (CPM) 
        prioritizes the immediate shrinking of a tumor by targeting the major 
        subclone. DPM uses evolutionary precision medicine based on computer 
        simulations to predict the probability of drug resistance developing 
        in each of the subclones and targets subclones most likely to develop 
        multi-drug resistance in the future. Thus, DPM aims to maximize 
        long-term survival and minimize relapses through balancing the 
        prevention of multi-drug resistance with the shrinking of the tumor 
        size. It is not a new drug but a novel personalized treatment sequence 
        recommendation, for instance, it may recommend that later line drugs be 
        used earlier than usual with the goal of preventing drug resistance. 
        Importantly, DPM is a decision tool meant to advise a physician, not 
        replace the ultimate judgement of the practitioner as to what is best 
        for a given patient."),
      h3("DPM versus CPM"),
      p("The philosophical differences between DPM and CPM are summarized in Table 1 below."),
      column(12,tags$img(src = "dpmcpm_table1.png", width = "50%")),
      p("One of the earliest descriptions of evolutionary precision medicine in 
      cancer is a Beckman et al. in paper from 2012, where the concept is 
      introduced as “nonstandard personalized medicine” [1]. Results from later 
      in silico experiments suggest a highly statistically significant 
      improvement in overall survival on DPM as displayed in Figure 1 [2]."),
      column(12,tags$img(src = "dpm_figure_mccoy.png", width = "50%")),
      p("Figure 1 communicates an important finding that 2-move DPM is nearly 
        as effective as 40-move DPM. In this case, a “move” is a treatment 
        decision made every 6 weeks. This discovery led to the development of 
        a practical, biomarker-based evolutionary classifier to determine which
        patients stand to benefit the most from DPM."),
      h3("Evolutionary Classifiers"),
      p("While DPM significantly improves outcomes compared to CPM for many 
        virtual patients, not all patients see as much of a benefit. Using DPM 
        for a patient who is unlikely to benefit has negative consequences with
        respect to cost, time, and patient burden due to the regular subclone
        monitoring (importantly, there is no evidence that there would be 
        negative consequences with respect to survival time). McCoy et al. 
        [2]  identified an evolutionary classifier (EC) with high predictive 
        accuracy as to whose survival outcomes would greatly benefit from DPM 
        of the 3 million virtual patients. First, McCoy et al. determined that 
        the first two treatment moves of DPM provide most of the clinical 
        benefit, thus limiting the need for subclone monitoring to just the 
        first two treatment moves. An evolutionary classifier naturally arose 
        from this finding: if some combination of the first proposed two 
        treatment moves differs between DPM and CPM, the patient may benefit 
        from DPM. If the first two proposed moves are the same, the patient is 
        unlikely to benefit from DPM more than CPM."),
      h3("Implementation for Drug Developers"),
      p("Theoretically, DPM could be a useful treatment strategy for any type of
        cancer. However, the greatest potential for impact in a DPM in vivo 
        trial lies in solid tumors with high intratumoral heterogeneity for 
        which there are multiple non-cross-resistant therapies available. 
        For example, ER+/HER2+ breast cancer serves as an ideal initial 
        indication for DPM. Non-small cell lung cancer, colorectal cancer, 
        and melanoma also hold great potential for exhibiting DPM’s 
        effectiveness."),
      p("Additionally, the principles of DPM can be integrated throughout the 
        drug development lifecycle to maximize the probability of a successful 
        clinical trial. For instance, a new therapeutic agent could be 
        evaluated in a DPM framework compared to existing therapeutic agents. 
        Instead of simply evaluating the new agent as a monotherapy compared 
        to existing therapies, the nuances of DPM’s recommendations would allow 
        for hypothesis testing of the drug’s optimal role within a broader 
        evolutionary strategy."),
      p("Implementing DPM in a clinical trial does not come without its 
        difficulties. Table 2 summarizes a wide array of potential challenges 
        of an in vivo DPM trial and proposed solutions to these challenges. 
        Though thoughtful planning would be required, the potential benefit 
        of DPM-based strategies is well worth the investment."),
      column(12,tags$img(src = "dpmchallenges_table2.png", width = "50%",
                         style = "margin-bottom: 30px;")),
      br(),
      h3("Utility of this App"),
      p("This app allows users to explore a variety of DPM versus CPM 
        simulations using the same 3 million patient dataset that was used in 
        previously mentioned in silico experiments. On the DPM trial simulations
        tab (targeted at statisticians and clinical trialists), users can choose
        parameter values to simulate a specific clinical trial of interest for
        testing DPM versus CPM. They can define the evolutionary classifier in
        a variety of ways and view results stratified by those predicted to 
        benefit from DPM and those predicted to not benefit. On the 
        patient-level decision making tab (targeted at clinicians), users can 
        observe high-level trends for patients on DPM and patients on CPM to 
        determine if DPM would benefit a particular patient."),
      br(),
      p("[1] R.A. Beckman, G.S. Schemmann,& C. Yeang, Impact of genetic dynamics and single-cell 
      heterogeneity on development of nonstandard personalized medicine strategies for cancer, Proc. 
      Natl. Acad. Sci. U.S.A. 109 (36) 14586-14591, https://doi.org/10.1073/pnas.1203559109 (2012)."),
      p("[2] McCoy M, Yeang CH, Bahnassy S, Tam S, Riggins RB, Parashar D, Beckman 
      RA. Generalized Evolutionary Classifier for Evolutionary Guided Precision Medicine. 
      JCO Precis Oncol. 2025 Mar;9:e2300714. doi: 10.1200/PO.23.00714. Epub 2025 Mar 13. 
      PMID: 40080755; PMCID: PMC11922188.")
      )
  ),
  
  #clinical trial simulations tab
  tabPanel(
    title="DPM Trial Simulations",
    page_sidebar(
  # Sidebar panel for inputs ----
    sidebar = sidebar(
    # Input: total sample size ----
    numericInput(
      inputId="N",
      label="Total Sample Size:",
      value=500,
      min = 100,
      max = NA,
      step = NA,
      width = NULL
    ),
    # Input: Trial Design
    selectInput(
      inputId="design",
      label="Trial Design",
      choices=c("A","B","C"),
      selected = NULL,
      multiple = FALSE,
      selectize = TRUE,
      width = NULL,
      size = NULL
    ),
    # Input: Length of Trial
    selectInput(
      inputId="trial_length",
      label="Length of Trial (years):",
      choices=c(1,2,3,4,5),
      selected = NULL,
      multiple = FALSE,
      selectize = TRUE,
      width = NULL,
      size = NULL
    ),
    #Input: Evolutionary Classifier (EC) choice
    selectInput(
      inputId="EC",
      label="Evolutionary Classifier Benefit Group Defined by:",
      choices=c("Either of first 2 moves differ","First move differs",
                "Second move differs","Both moves differ"),
      selected = NULL,
      multiple = FALSE,
      selectize = TRUE,
      width = NULL,
      size = NULL
    ),
    #user input: random seed
    numericInput(
      inputId="seed",
      label="Random Seed",
      value=92721,
      min = NA,
      max = NA,
      step = NA,
      width = NULL
    ),
    #user input: number of iterations
    numericInput(
      inputId="its",
      label="Number of Iterations",
      value=1,
      min = NA,
      max = NA,
      step = NA,
      width = NULL
    ),
    p("Note: 100 iterations takes about 90 seconds to run on a laptop"),
    submitButton(text = "Apply Changes", icon = NULL, width = NULL),
    downloadButton('download',"Download Trial Statistics"),
  ),
  #setting up static images of 3 trial designs at the top of the app screen
  fluidRow(
    column(4, tags$img(src = "triala_2.png", width = "100%")),
    column(4, tags$img(src = "trialb_2.png", width = "100%")),
    column(4, tags$img(src = "trialc_4.png", width = "100%"))
  ),
  tags$hr(style = "margin-top: 1px; margin-bottom: 1px;"),
  
  #Trial summary paragraph printed under trial design images
  fluidRow(
    column(12,
           h4("Trial Summary"),
           verbatimTextOutput("trialSummary")
    )
  ),
  #Benefit group and non-benefit group KM plots
  fluidRow(
    column(6, plotOutput("KMPlot_benefit", height = "auto")),
    column(6, plotOutput("KMPlot_nonbenefit", height = "auto"))
  )
  )
  ),

  #Patient-level decision-making tab
  tabPanel(
    title="Patient-Level Decision Making",
    page_sidebar(
      # Sidebar panel for inputs
      sidebar = sidebar(
        # Input: total sample size
        numericInput(
          inputId="clinN",
          label="Total Sample Size:",
          value=500,
          min = 100,
          max = NA,
          step = NA,
          width = NULL
        ),
        #user input: EC choice
        selectInput(
          inputId="clinEC",
          label="DPM Predicted Benefit Group Defined by:",
          choices=c("Either of first 2 moves differ","First move differs",
                    "Second move differs","Both moves differ"),
          selected = NULL,
          multiple = FALSE,
          selectize = TRUE,
          width = NULL,
          size = NULL
        ),
      submitButton(text = "Apply Changes", icon = NULL, width = NULL)
    ),
    #output for patient-level decision making
    #Results summary paragraph
    fluidRow(
      column(12,
             h4("Results Summary"),
             verbatimTextOutput("clintrialSummary")
      )
    ),
    #KM plots for benefit and non-benefit groups
    fluidRow(
      column(6, plotOutput("clin_KMPlot_benefit", height = "auto")),
      column(6, plotOutput("clin_KMPlot_nonbenefit", height = "auto"))
    )
     )
)
)

#This section runs the actual trial simulation and creates a list of
#output to print out and display
server<-function(input, output, session) {
    
    #This section is reactive and reruns every time the app reloads
    #or a user hits "apply changes". Starting with results for the 
    #DPM trial simulations tab.
    simulationResults <- reactive({
      
      #creating empty vectors/lists for output of each iteration
      acc<-vector()
      sens<-vector()
      spec<-vector()
      hr_1<-vector()
      confint_1<-list()
      hr_0<-vector()
      confint_0<-list()
      pwr_1<-vector()
      pwr_0<-vector()
      pred_ben<-vector()
      true_ben<-vector()
      kmfit_0<-list()
      kmfit_1<-list()
      bengp<-list()
      nonbengp<-list()
      all_samples<-list()
      medsurvDPM1<-list()
      medsurvCPM1<-list()
      medsurvDPM0<-list()
      medsurvCPM0<-list()
      it_medsurvDPM1<-vector()
      it_medsurvCPM1<-vector()
      it_medsurvDPM0<-vector()
      it_medsurvCPM0<-vector()
      
      #setting seed for sampling
      set.seed(input$seed)
    
      #looping through trial simulations for as many iterations are input
      #by user
      for (i in 1:input$its){
        
        #sub-setting survival data to trial length (user input)
        trial_length<-(as.numeric(input$trial_length))
        dat$Survival_DPMtrial<-ifelse(dat$Survival_DPMtrial>(365.25*trial_length),
                                      365.25*trial_length,
                                      dat$Survival_DPMtrial)
        dat$Survival_CPM<-ifelse(dat$Survival_CPM>(365.25*trial_length),
                                 365.25*trial_length,
                                 dat$Survival_CPM)
        
        
        #creating binary benefit vs non-benefit group based on selected EC:
        
        #only if both moves same is someone non-benefit
        if(input$EC=="Either of first 2 moves differ"){
          dat$benefit<-ifelse(dat$EC_category=="both_same",0,1)}
        
        #if first move is different then benefit, otherwise non-benefit (EC1)
        if(input$EC=="First move differs"){
          dat$benefit<-ifelse(dat$EC_category %in% c("both_diff","second_same_only"),
                              1,0)}
        
        #if second move is different then benefit, otherwise non-benefit (EC2)
        if(input$EC=="Second move differs"){
          dat$benefit<-ifelse(dat$EC_category %in% c("both_diff","first_same_only"),
                              1,0)}
        
        #only if both moves differ is someone benefit
        if(input$EC=="Both moves differ"){
          dat$benefit<-ifelse(dat$EC_category=="both_diff",1,0)
        }
        
        #randomly selecting N participants- may add additional sampling options
        #at some point in the future
        fullsamp<-dat[sample(nrow(dat), input$N), ]
        
        #adding iteration as variable to keep track
        fullsamp$iteration <- i
        
        #Trial Design A: half to control, half to EC split
        if(input$design=="A"){
          fullsamp <- fullsamp %>% 
            mutate(arm=sample(rep(c("EC","No EC"),length.out=n()))) %>% ungroup()
          
          fullsamp <- fullsamp %>% group_by(arm) %>%
            mutate(DPM=if(unique(arm)=="No EC"){0}
                   else{
                     ifelse(benefit==1,1,0)
                   })
        }
        
        
        #Design B: half to randomized treatment, half to EC split
        if(input$design=="B"){
          fullsamp <- fullsamp %>% 
            mutate(arm=sample(rep(c("EC","No EC"),length.out=n()))) %>% ungroup()
          
          fullsamp <- fullsamp %>% group_by(arm) %>%
            mutate(DPM=if(unique(arm)=="No EC"){
              sample(rep(c(0,1),length.out=sum(arm=="No EC")))
            }
            else{ifelse(benefit==1,1,0)
            })
        }
        
        #design C: now putting half on DPM and half on CPM within each benefit stratum
        if(input$design=="C"){
          fullsamp <- fullsamp %>% group_by(benefit) %>%
            mutate(DPM=sample(rep(c(1,0),length.out=n()))) %>% ungroup()
        }
        
        
        #creating survival time variable depending on which treatment they 
        #were assigned, using DPM_trial for those on DPM
        fullsamp$Survival_time<-ifelse(fullsamp$DPM==0,fullsamp$Survival_CPM,
                                       fullsamp$Survival_DPMtrial)
        #creating survival indicator- those that make it to trial end on their 
        #chosen treatment survive, everyone else dies
        fullsamp$death<-ifelse(fullsamp$Survival_time>=365.25*trial_length,0,1)
        
        #splitting into benefit and non-benefit groups
        bengp[[i]]<-fullsamp[fullsamp$benefit==1,]
        nonbengp[[i]]<-fullsamp[fullsamp$benefit==0,]
        
        #calculating overall median survival by DPM group by benefit group
        medsurvDPM1[[i]]<-unlist(bengp[[i]][bengp[[i]]$DPM==1,"Survival_time"])
        medsurvCPM1[[i]]<-unlist(bengp[[i]][bengp[[i]]$DPM==0,"Survival_time"])
        medsurvDPM0[[i]]<-unlist(nonbengp[[i]][nonbengp[[i]]$DPM==1,"Survival_time"])
        medsurvCPM0[[i]]<-unlist(nonbengp[[i]][nonbengp[[i]]$DPM==0,"Survival_time"])
        
        #calculating median survival for each iteration to use in output data
        it_medsurvDPM1[i]<-median(unlist(bengp[[i]][bengp[[i]]$DPM==1,"Survival_time"]))
        it_medsurvCPM1[i]<-median(unlist(bengp[[i]][bengp[[i]]$DPM==0,"Survival_time"]))
        it_medsurvDPM0[i]<-median(unlist(nonbengp[[i]][nonbengp[[i]]$DPM==1,"Survival_time"]))
        it_medsurvCPM0[i]<-median(unlist(nonbengp[[i]][nonbengp[[i]]$DPM==0,"Survival_time"]))
        
        #creating KM curve graph by treatment group for expected benefit group
        #and expected non-benefit group based on EC
        kmfit_1[[i]] <- survfit(Surv(Survival_time, death == 1) ~ DPM,
                                data=bengp[[i]])
        coxmodel_1 <- coxph(Surv(Survival_time, death) ~ DPM, 
                            data = bengp[[i]])
        hr_1[i]<-round(exp(coef(coxmodel_1)),2)
        confint_1[[i]]<-round(exp(confint(coxmodel_1)),2)
        dimnames(confint_1[[i]])<-NULL
        
        #non-benefit group
        kmfit_0[[i]] <- survfit(Surv(Survival_time, death == 1) ~ DPM,
                                data=nonbengp[[i]])
        coxmodel_0 <- coxph(Surv(Survival_time, death) ~ DPM, 
                            data = nonbengp[[i]])
        hr_0[i]<-round(exp(coef(coxmodel_0)),2)
        confint_0[[i]]<-round(exp(confint(coxmodel_0)),2)
        dimnames(confint_0[[i]])<-NULL
        
        #calculating power for both groups
        pwr_1[i]<-round(powerCT.default(nE=sum(bengp[[i]]$DPM==1),
                                        nC=sum(bengp[[i]]$DPM==0),
                                        pE=sum(bengp[[i]]$death==1&bengp[[i]]$DPM==1)/sum(bengp[[i]]$DPM==1),
                                        pC=sum(bengp[[i]]$death==1&bengp[[i]]$DPM==0)/sum(bengp[[i]]$DPM==0),
                                        RR=hr_1[i],
                                        alpha=0.05),3)
        
        pwr_0[i]<-round(powerCT.default(nE=sum(nonbengp[[i]]$DPM==1),
                                        nC=sum(nonbengp[[i]]$DPM==0),
                                        pE=sum(nonbengp[[i]]$death==1&nonbengp[[i]]$DPM==1)/sum(nonbengp[[i]]$DPM==1),
                                        pC=sum(nonbengp[[i]]$death==1&nonbengp[[i]]$DPM==0)/sum(nonbengp[[i]]$DPM==0),
                                        RR=hr_0[i],
                                        alpha=0.05),3)
      
        #creating custom theme for graph displays on app
        custom_theme <- theme_survminer() +
          theme(axis.title.x = element_blank(),
                axis.title.y = element_blank(),
                legend.position="none")
        
        #calculating statistics on EC performance
        
        #Indicator for true benefit received from DPM
        fullsamp$True_benefit<-with(fullsamp,ifelse(Survival_CPM*1.25<Survival_DPMtrial & 
                                                      Survival_DPMtrial-Survival_CPM>60,1,0))
        
        #accuracy
        acc[i]<-round(nrow(fullsamp[(fullsamp$True_benefit==0 & fullsamp$benefit==0)|
                                      (fullsamp$True_benefit==1 & fullsamp$benefit==1),])/
                        nrow(fullsamp),2)
        
        #sensitivity
        sens[i]<-round(nrow(fullsamp[fullsamp$True_benefit==1 & fullsamp$benefit==1,])/
                         nrow(fullsamp[fullsamp$True_benefit==1,]),2)
        
        #specificity
        spec[i]<-round(nrow(fullsamp[fullsamp$True_benefit==0 & fullsamp$benefit==0,])/
                         nrow(fullsamp[fullsamp$True_benefit==0,]),2)
        
        #predicted and true benefit statistics to report
        pred_ben[i]<-nrow(fullsamp[fullsamp$benefit==1,])
        true_ben[i]<-nrow(fullsamp[fullsamp$benefit==1&fullsamp$True_benefit==1,])
        
        #storing all data from all iterations together
        all_samples[[i]] <- fullsamp
        
      } #end of for loop for trial iterations
      
      
      #calculating some summary statistics to use on graphs
      mean_hr_1 <- round(mean(hr_1),2)
      #using percentiles for confidence intervals for more than 1 iteration
      if(input$its==1){
        mean_confint_1 <- confint_1[[1]]
      }
      else{
        mean_confint_1 <- round(c(quantile(hr_1,0.025),quantile(hr_1,0.975)),2)
      }
      mean_hr_0 <- round(mean(hr_0),2)
      if(input$its==1){
        mean_confint_0 <- confint_0[[1]]
      }
      else if (input$design %in% c("B","C")){
        mean_confint_0 <- round(c(quantile(hr_0,0.025),quantile(hr_0,0.975)),2)
      }
      else if (input$design=="A"){
        mean_confint_0<-c(NA,NA)
      }
      mean_pwr_1 <- round(mean(pwr_1),3)
      pwr_1_975 <- round(quantile(pwr_1,0.975,na.rm=TRUE),2)
      pwr_1_025 <- round(quantile(pwr_1,0.025,na.rm=TRUE),2)
      mean_pwr_0 <- round(mean(pwr_0),3)
      pwr_0_975 <- round(quantile(pwr_0,0.975,na.rm=TRUE),2)
      pwr_0_025 <- round(quantile(pwr_0,0.025,na.rm=TRUE),2)
      med_survDPM1 <- round(median(unlist(medsurvDPM1)),1)
      med_survCPM1 <- round(median(unlist(medsurvCPM1)),1)
      med_survDPM0 <- round(median(unlist(medsurvDPM0)),1)
      med_survCPM0 <- round(median(unlist(medsurvCPM0)),1)
      
      
      #combining all sample data together
      combined_data <- do.call(rbind, all_samples)
      #now doing that for bengp and nonbengp
      pooled_bengp <-do.call(rbind, bengp)
      pooled_nonbengp <-do.call(rbind, nonbengp)
      
      #creating survfit object of all iterations pooled to use for graphing
      pooled_fit_1 <- survfit(Surv(Survival_time, death) ~ DPM, 
                              data = pooled_bengp)
      pooled_fit_0 <- survfit(Surv(Survival_time, death) ~ DPM, 
                              data = pooled_nonbengp)
      
      #creating custom titles for graphs depending on number of iterations
      if (input$its==1){
        bentitle<-paste0("Predicted Benefit Group: ",trial_length," Year Survival on DPM versus CPM")
        nonbentitle<-paste0("Predicted Non-Benefit Group: ",
                            trial_length," Year Survival on DPM versus CPM")
      }
      else if (input$its>1){
        bentitle<-paste0("Predicted Benefit Group: ",
                         trial_length," Year Survival on DPM versus CPM \n Pooled Over All Iterations")
        nonbentitle<-paste0("Predicted Non-Benefit Group: ",
                            trial_length," Year Survival on DPM versus CPM \n Pooled Over All Iterations")
      }
      
      #benefit group plot (pooled)
      pool_survplot_1<-ggsurvplot(pooled_fit_1, 
                                  data = pooled_bengp,
                                  conf.int = TRUE, censor = FALSE,
                                  legend.labs = c("CPM", "DPM"),
                                  xlab="Time (Days)",
                                  legend.title="Treatment",
                                  xlim=c(0,trial_length*365.25*1.07),
                                  ggtheme = theme_classic(),      
                                  censor.shape = "",
                                  title=bentitle,
                                  tables.theme = custom_theme,
                                  risk.table = TRUE,        # Add risk table
                                  risk.table.col = "strata",
                                  risk.table.height = 0.2)
      #different annotations depending on number of iterations
      if (input$its==1){
        pool_survplot_1$plot <- pool_survplot_1$plot + 
          annotate("text",x=trial_length*365.25*0.7,y=0.98,label=paste("Hazard Ratio: ",mean_hr_1,
                                                                       "(",mean_confint_1[1],",",mean_confint_1[2],")"))+
          annotate("text",x=trial_length*365.25*0.7,y=0.9,label=paste("Power Testing DPM vs. CPM:",mean_pwr_1))+
          annotate("text",x=trial_length*365.25*0.1,y=0.16,label=paste("Median Survival"))+
          annotate("text",x=trial_length*365.25*0.1,y=0.08,label=paste("CPM: ",med_survCPM1," days"))+
          annotate("text",x=trial_length*365.25*0.1,y=0,label=paste("DPM: ",med_survDPM1," days"))+
          theme(legend.position = c(0.92,0.9))
      }
      else{
        pool_survplot_1$plot <- pool_survplot_1$plot + 
          annotate("text",x=trial_length*365.25*0.65,y=0.99,label=paste("Mean Hazard Ratio: ",mean_hr_1,
                                                                       "(",mean_confint_1[1],",",mean_confint_1[2],")"))+
          annotate("text",x=trial_length*365.25*0.65,y=0.92,label=paste("Mean Power: ",mean_pwr_1))+
          annotate("text",x=trial_length*365.25*0.65,y=0.85,label=paste("2.5% Power: ",pwr_1_025," | 97.5% Power: ",pwr_1_975))+
          annotate("text",x=trial_length*365.25*0.1,y=0.22,label=paste("Overall"))+
          annotate("text",x=trial_length*365.25*0.1,y=0.16,label=paste("Median Survival"))+
          annotate("text",x=trial_length*365.25*0.1,y=0.08,label=paste("CPM: ",med_survCPM1," days"))+
          annotate("text",x=trial_length*365.25*0.1,y=0,label=paste("DPM: ",med_survDPM1," days"))+
          theme(legend.position = c(0.92,0.9))  
      }
 
      
      #non-benefit group pooled plot
      pool_survplot_0<-ggsurvplot(pooled_fit_0, data = pooled_nonbengp,
                                  conf.int = TRUE, censor = FALSE,
                                  legend.labs = c("CPM", "DPM")[sort(unique(pooled_nonbengp$DPM)) + 1],
                                  legend.title="Treatment",
                                  xlab="Time (Days)",
                                  xlim=c(0,trial_length*365.25*1.07),
                                  ggtheme = theme_classic(),      
                                  censor.shape = "",
                                  title=nonbentitle,
                                  tables.theme = custom_theme,
                                  risk.table = TRUE,        # Add risk table
                                  risk.table.col = "strata",
                                  risk.table.height = 0.2)
      #creating annotations based on how many iterations were run
      if (input$its==1){
        pool_survplot_0$plot <- pool_survplot_0$plot + 
          annotate("text",x=trial_length*365.25*0.7,y=0.98,label=paste("Hazard Ratio: ",mean_hr_0,
                                                                       "(",mean_confint_0[1],",",mean_confint_0[2],")"))+
          annotate("text",x=trial_length*365.25*0.7,y=0.9,label=paste("Power Testing DPM vs. CPM:",mean_pwr_0))+
          annotate("text",x=trial_length*365.25*0.1,y=0.16,label=paste("Median Survival"))+
          annotate("text",x=trial_length*365.25*0.1,y=0.08,label=paste("CPM: ",med_survCPM0," days"))+
          annotate("text",x=trial_length*365.25*0.1,y=0,label=paste("DPM: ",med_survDPM0," days"))+
          theme(legend.position = c(0.92,0.9)) 
      }
      else {
        pool_survplot_0$plot <- pool_survplot_0$plot + 
          annotate("text",x=trial_length*365.25*0.65,y=0.99,label=paste("Mean Hazard Ratio: ",mean_hr_0,
                                                                        "(",mean_confint_0[1],",",mean_confint_0[2],")"))+
          annotate("text",x=trial_length*365.25*0.65,y=0.92,label=paste("Mean Power: ",mean_pwr_0))+
          annotate("text",x=trial_length*365.25*0.65,y=0.85,label=paste("2.5% Power: ",pwr_0_025," | 97.5% Power: ",pwr_0_975))+
          annotate("text",x=trial_length*365.25*0.1,y=0.22,label=paste("Overall"))+
          annotate("text",x=trial_length*365.25*0.1,y=0.16,label=paste("Median Survival"))+
          annotate("text",x=trial_length*365.25*0.1,y=0.08,label=paste("CPM: ",med_survCPM0," days"))+
          annotate("text",x=trial_length*365.25*0.1,y=0,label=paste("DPM: ",med_survDPM0," days"))+
          theme(legend.position = c(0.92,0.9)) 
      }
      #creating total sample size variable to use in trial summary
      total_samp<-input$N*input$its
      
      
      
      ##### clinician app tab (patient-level decision making tab) ######
      
      #sub-setting survival clin_data to trial length
      clin_dat<-fread("data/EC_survival_and_params.csv")
      clin_trial_length<-5
      clin_dat$Survival_DPMtrial<-ifelse(clin_dat$Survival_DPMtrial>(365.25*clin_trial_length),
                                         365.25*clin_trial_length,
                                         clin_dat$Survival_DPMtrial)
      clin_dat$Survival_CPM<-ifelse(clin_dat$Survival_CPM>(365.25*clin_trial_length),
                                    365.25*clin_trial_length,
                                    clin_dat$Survival_CPM)
      
      #creating binary benefit vs non-benefit group:
      
      #only if both moves same is someone non-benefit
      if(input$clinEC=="Either of first 2 moves differ"){
        clin_dat$benefit<-ifelse(clin_dat$EC_category=="both_same",0,1)}
      
      #if first move is different then benefit, otherwise non-benefit (EC1)
      if(input$clinEC=="First move differs"){
        clin_dat$benefit<-ifelse(clin_dat$EC_category %in% c("both_diff","second_same_only"),
                                 1,0)}
      
      #if second move is different then benefit, otherwise non-benefit (EC2)
      if(input$clinEC=="Second move differs"){
        clin_dat$benefit<-ifelse(clin_dat$EC_category %in% c("both_diff","first_same_only"),
                                 1,0)}
      
      #only if both moves differ is someone benefit
      if(input$clinEC=="Both moves differ"){
        clin_dat$benefit<-ifelse(clin_dat$EC_category=="both_diff",1,0)
      }
      
      #randomly selecting N participants- may add additional sampling options
      #at some point
      clin_fullsamp<-clin_dat[sample(nrow(clin_dat), input$clinN), ]
      
      #only design C for clinician tab
      clin_fullsamp <- clin_fullsamp %>% group_by(benefit) %>%
        mutate(DPM=sample(rep(c(1,0),length.out=n()))) %>% ungroup()
      
      #creating survival time variable depending on which treatment they 
      #were assigned, using DPM_trial for those on DPM
      clin_fullsamp$Survival_time<-ifelse(clin_fullsamp$DPM==0,clin_fullsamp$Survival_CPM,
                                          clin_fullsamp$Survival_DPMtrial)
      #creating survival indicator- those that make it to trial end on their 
      #chosen treatment survive, everyone else dies
      clin_fullsamp$death<-ifelse(clin_fullsamp$Survival_time>=365.25*clin_trial_length,0,1)
      
      #splitting into benefit and non-benefit groups
      clin_bengp<-clin_fullsamp[clin_fullsamp$benefit==1,]
      clin_nonbengp<-clin_fullsamp[clin_fullsamp$benefit==0,]
      
      #calculating median survival by DPM group by benefit group
      clin_medsurvDPM1<-median(unlist(clin_bengp[clin_bengp$DPM==1,"Survival_time"]))
      clin_medsurvCPM1<-median(unlist(clin_bengp[clin_bengp$DPM==0,"Survival_time"]))
      clin_medsurvDPM0<-median(unlist(clin_nonbengp[clin_nonbengp$DPM==1,"Survival_time"]))
      clin_medsurvCPM0<-median(unlist(clin_nonbengp[clin_nonbengp$DPM==0,"Survival_time"]))
      
      #creating KM curve graph by treatment group for expected benefit group
      #and expected non-benefit group based on EC
      clin_kmfit_1 <- survfit(Surv(Survival_time, death == 1) ~ DPM,
                              data=clin_bengp)
      clin_coxmodel_1 <- coxph(Surv(Survival_time, death) ~ DPM, 
                               data = clin_bengp)
      clin_p_1<-summary(clin_coxmodel_1)$coefficients[, "Pr(>|z|)"]
      clin_hr_1<-round(exp(coef(clin_coxmodel_1)),2)
      clin_confint_1<-round(exp(confint(clin_coxmodel_1)),2)
      dimnames(clin_confint_1)<-NULL
      
      #non-benefit group
      clin_kmfit_0 <- survfit(Surv(Survival_time, death == 1) ~ DPM,
                              data=clin_nonbengp)
      clin_coxmodel_0 <- coxph(Surv(Survival_time, death) ~ DPM, 
                               data = clin_nonbengp)
      clin_p_0<-summary(clin_coxmodel_0)$coefficients[, "Pr(>|z|)"]
      clin_hr_0<-round(exp(coef(clin_coxmodel_0)),2)
      clin_confint_0<-round(exp(confint(clin_coxmodel_0)),2)
      dimnames(clin_confint_0)<-NULL
      
      #calculating power for both groups
      clin_pwr_1<-round(powerCT.default(nE=sum(clin_bengp$DPM==1),
                                        nC=sum(clin_bengp$DPM==0),
                                        pE=sum(clin_bengp$death==1&clin_bengp$DPM==1)/sum(clin_bengp$DPM==1),
                                        pC=sum(clin_bengp$death==1&clin_bengp$DPM==0)/sum(clin_bengp$DPM==0),
                                        RR=clin_hr_1,
                                        alpha=0.05),3)
      
      clin_pwr_0<-round(powerCT.default(nE=sum(clin_nonbengp$DPM==1),
                                        nC=sum(clin_nonbengp$DPM==0),
                                        pE=sum(clin_nonbengp$death==1&clin_nonbengp$DPM==1)/sum(clin_nonbengp$DPM==1),
                                        pC=sum(clin_nonbengp$death==1&clin_nonbengp$DPM==0)/sum(clin_nonbengp$DPM==0),
                                        RR=clin_hr_0,
                                        alpha=0.05),3)
      
      #creating custom theme for plot display
      custom_theme <- theme_survminer() +
        theme(axis.title.x = element_blank(),
              axis.title.y = element_blank(),
              legend.position="none")
      
      #calculating statistics on EC performance
      
      #Indicator for true benefit received from DPM
      clin_fullsamp$True_benefit<-with(clin_fullsamp,ifelse(Survival_CPM*1.25<Survival_DPMtrial & 
                                                              Survival_DPMtrial-Survival_CPM>60,1,0))
      
      #accuracy
      clin_acc<-round(nrow(clin_fullsamp[(clin_fullsamp$True_benefit==0 & clin_fullsamp$benefit==0)|
                                      (clin_fullsamp$True_benefit==1 & clin_fullsamp$benefit==1),])/
                   nrow(clin_fullsamp),2)
      
      #sensitivity
      clin_sens<-round(nrow(clin_fullsamp[clin_fullsamp$True_benefit==1 & clin_fullsamp$benefit==1,])/
                    nrow(clin_fullsamp[clin_fullsamp$True_benefit==1,]),2)
      
      #specificity
      clin_spec<-round(nrow(clin_fullsamp[clin_fullsamp$True_benefit==0 & clin_fullsamp$benefit==0,])/
                    nrow(clin_fullsamp[clin_fullsamp$True_benefit==0,]),2)
      
      #predicted and true benefit statistics to report
      clin_pred_ben<-nrow(clin_fullsamp[clin_fullsamp$benefit==1,])
      clin_true_ben<-nrow(clin_fullsamp[clin_fullsamp$benefit==1&clin_fullsamp$True_benefit==1,])
      
      #creating KM plot for benefit group for clinician tab
      clin_survplot_1<-ggsurvplot(clin_kmfit_1, 
                                  data = clin_bengp,
                                  conf.int = TRUE, censor = FALSE,
                                  legend.labs = c("CPM", "DPM"),
                                  xlab="Time (Days)",
                                  legend.title="Treatment",
                                  xlim=c(0,clin_trial_length*365.25*1.07),
                                  ggtheme = theme_classic(),      
                                  censor.shape = "",
                                  title="Predicted Benefit Group: 5 Year Survival on DPM versus CPM",
                                  tables.theme = custom_theme,
                                  risk.table = TRUE,        # Add risk table
                                  risk.table.col = "strata",
                                  risk.table.height = 0.2)
      clin_survplot_1$plot <- clin_survplot_1$plot + 
        annotate("text",x=clin_trial_length*365.25*0.7,y=0.98,label=paste("Hazard Ratio: ",clin_hr_1,
                                                                     "(",clin_confint_1[1],",",clin_confint_1[2],")"))+
        annotate("text",x=clin_trial_length*365.25*0.7,y=0.88,label=paste("Median Survival"))+
        annotate("text",x=clin_trial_length*365.25*0.7,y=0.8,label=paste("CPM: ",clin_medsurvCPM1," days"))+
        annotate("text",x=clin_trial_length*365.25*0.7,y=0.72,label=paste("DPM: ",clin_medsurvDPM1," days"))+
        theme(legend.position = c(0.92,0.83))  
      
      #non-benefit group pooled plot
      clin_survplot_0<-ggsurvplot(clin_kmfit_0, data = clin_nonbengp,
                                  conf.int = TRUE, censor = FALSE,
                                  legend.labs = c("CPM", "DPM"),
                                  legend.title="Treatment",
                                  xlab="Time (Days)",
                                  xlim=c(0,clin_trial_length*365.25*1.07),
                                  ggtheme = theme_classic(),      
                                  censor.shape = "",
                                  title="Predicted Non-Benefit Group: 5 Year Survival on DPM versus CPM",
                                  tables.theme = custom_theme,
                                  risk.table = TRUE,        # Add risk table
                                  risk.table.col = "strata",
                                  risk.table.height = 0.2)
      clin_survplot_0$plot <- clin_survplot_0$plot + 
        annotate("text",x=clin_trial_length*365.25*0.7,y=0.98,label=paste("Hazard Ratio: ",clin_hr_0,
                                                                     "(",clin_confint_0[1],",",clin_confint_0[2],")"))+
        annotate("text",x=clin_trial_length*365.25*0.7,y=0.88,label=paste("Median Survival"))+
        annotate("text",x=clin_trial_length*365.25*0.7,y=0.8,label=paste("CPM: ",clin_medsurvCPM0," days"))+
        annotate("text",x=clin_trial_length*365.25*0.7,y=0.72,label=paste("DPM: ",clin_medsurvDPM0," days"))+
        theme(legend.position = c(0.92,0.83)) 
      
      #creating data frame for download of summary statistics from trial simulations tab
      downdata <- data.frame(
        Sample_Size = rep(input$N, input$its),Trial_Design = rep(input$design, input$its),
        Evolutionary_Classifier = rep(input$EC, input$its),
        Trial_Length = trial_length,EC_Accuracy = acc,EC_Sensitivity = sens,EC_Specificity = spec,
        HR_BenefitGroup = hr_1,CILower_HR_BenGp=sapply(confint_1, `[`, 1),CIUpper_HR_BenGp=sapply(confint_1, `[`, 2),
        HR_NonBenefitGroup = hr_0,CILower_HR_NonBenGp=sapply(confint_0, `[`, 1),CIUpper_HR_NonBenGp=sapply(confint_0, `[`, 2),
        Power_BenefitGroup = pwr_1,
        Power_NonBenefitGroup = pwr_0,Median_Survival_DPM_BenGroup = it_medsurvDPM1,
        Median_Survival_CPM_BenGroup = it_medsurvCPM1,Median_Survival_DPM_NonBenGroup = it_medsurvDPM0,
        Median_Survival_CPM_NonBenGroup = it_medsurvCPM0)
      n <- if (is.null(nrow(downdata))) 1 else nrow(downdata)
      downdata$Iteration <- seq_len(n)
      downdata <- downdata[, c("Iteration", setdiff(names(downdata), "Iteration"))]
      

      # all output statistics, data, and plots to use in app
      list(
        acc = round(mean(acc),3),
        sens = round(mean(sens),3),
        spec = round(mean(spec),3),
        hr_1 = round(mean(hr_1),2),
        confint_1 = mean_confint_1,
        hr_0 = round(mean(hr_0),2),
        confint_0 = mean_confint_0,
        trial_length = trial_length,
        pred_ben = round(sum(pred_ben),0),
        true_ben = round(sum(true_ben),0),
        pwr_1 = round(mean(pwr_1),3),
        pwr_0 = round(mean(pwr_0),3),
        pool_survplot_0 = pool_survplot_0,
        pool_survplot_1 = pool_survplot_1,
        total_samp = total_samp,
        
        clin_acc = round(clin_acc,3),
        clin_sens = round(clin_sens,3),
        clin_spec = round(clin_spec,3),
        clin_hr_1 = round(clin_hr_1,2),
        clin_confint_1 = round(clin_confint_1,2),
        clin_hr_0 = round(clin_hr_0,2),
        clin_confint_0 = round(clin_confint_0,2),
        clin_trial_length = clin_trial_length,
        clin_pred_ben = round(clin_pred_ben,0),
        clin_true_ben = round(clin_true_ben,0),
        clin_pwr_1 = round(clin_pwr_1,3),
        clin_pwr_0 = round(clin_pwr_0,3),
        clin_survplot_0 = clin_survplot_0,
        clin_survplot_1 = clin_survplot_1,
        clin_p_1 = round(clin_p_1,3),
        clin_p_0 = round(clin_p_0,3),
        
        downdata = downdata
      )
      
    }) #end of reactive code
   
    #creating final output displays to use in user interface section
    #this is what will actually be seen on the app
    
    #trial summary paragraph for dpm trial simulations tab
    output$trialSummary <- renderText({
      res <- simulationResults()
      
      if (input$its==1){
        paste0("EC Accuracy: ", res$acc,
               " | EC Sensitivity: ", res$sens,
               " | EC Specificity: ", res$spec, "\n\n",
               if (input$design %in% c("B", "C")) {
                 paste0("Using trial design ",input$design," ",
                        "to simulate ",input$its," trial, we observe a hazard ratio of ",res$hr_1," (",res$confint_1[1],",",res$confint_1[2],") ",
                        "in the predicted benefit group.","\n", "In other words, the instantaneous risk of death at any given time point for those on DPM is ",
                        res$hr_1," times the risk in the CPM group over the ",res$trial_length," year trial. ",
                        "\n","Similarly, the instantaneous risk of death for those on DPM in the predicted non-benefit group is ",
                        res$hr_0," (",res$confint_0[1],",",res$confint_0[2],")",
                        " times the risk of those of CPM. ","\n", res$pred_ben," of the ",input$N," patients were predicted to benefit from DPM and ",
                        res$true_ben," of these patients actually did. These results are displayed in detail below.")
               } else {
                 paste0("Using trial design ",input$design," ",
                        "to simulate ",input$its," trial, we observe a hazard ratio of ",res$hr_1," (",res$confint_1[1],",",res$confint_1[2],") ",
                        "in the predicted benefit group.","\n", "In other words, the instantaneous risk of death at any given time point for those on DPM is ",
                        res$hr_1," times the risk in the CPM group over the ",res$trial_length," year trial. ", "\n",
                        "Due to trial design no patients predicted to not benefit from DPM were assigned DPM, so a hazard ratio cannot be calculated for this subgroup using design A.","\n",
                        res$pred_ben," of the ",input$N," patients were predicted to benefit from DPM and ",
                        res$true_ben," of these patients actually did.These results are displayed in detail below.")
               })
      }
      
      else if (input$its>1){
        paste0("Mean EC Accuracy: ", res$acc,
               " | Mean EC Sensitivity: ", res$sens,
               " | Mean EC Specificity: ", res$spec, "\n\n",
               if (input$design %in% c("B", "C")) {
                 paste0("Using trial design ",input$design," ",
                        "to simulate ",input$its," trials, we observe a mean hazard ratio of ",res$hr_1," (",res$confint_1[1],",",res$confint_1[2],") ",
                        "in the predicted benefit group.","\n", "In other words, the instantaneous risk of death at any given time point for those on DPM is ",
                        res$hr_1," times the risk in the CPM group over the ",res$trial_length," year trial. ",
                        "\n","Similarly, the instantaneous risk of death for those on DPM in the predicted non-benefit group is ",
                        res$hr_0," (",res$confint_0[1],",",res$confint_0[2],")",
                        " times the risk of those of CPM. ","\n", res$pred_ben," of the ",res$total_samp," patients were predicted to benefit from DPM and ",
                        res$true_ben," of these patients actually did. These results are displayed in detail below.",
                        "\n\n***Please note: Confidence intervals for hazard ratios and power statistics are calculated using percentiles when iterations > 1.",
                        "\nIntervals may not be robust for small numbers of iterations. Run at least 100 iterations for robust results.")
               } else {
                 paste0("Using trial design ",input$design," ",
                        "to simulate ",input$its," trials, we observe a mean hazard ratio of ",res$hr_1," (",res$confint_1[1],",",res$confint_1[2],") ",
                        "in the predicted benefit group.","\n", "In other words, the instantaneous risk of death at any given time point for those on DPM is ",
                        res$hr_1," times the risk in the CPM group over the ",res$trial_length," year trial. ", "\n",
                        "Due to trial design no patients predicted to not benefit from DPM were assigned DPM, so a hazard ratio cannot be calculated for this subgroup using design A.","\n",
                        res$pred_ben," of the ",res$total_samp," patients were predicted to benefit from DPM and ",
                        res$true_ben," of these patients actually did.These results are displayed in detail below.",
                        "\n\n***Please note: Confidence intervals for hazard ratios and power statistics are calculated using percentiles when iterations > 1.",
                        "\nIntervals may not be robust for small numbers of iterations. Run at least 100 iterations for robust results.")
               })
      }
      
    })
    
    #creating benefit plot output for trial simulations tab
      output$KMPlot_benefit <- renderPlot({
        res <- simulationResults()
        print(ggarrange(res$pool_survplot_1$plot, res$pool_survplot_1$table, ncol = 1, heights = c(2, 0.55)
                        ))
      }, height = function() {
        session$clientData$output_KMPlot_benefit_width * 0.75
      }
      )
  
    
    #creating non-benefit plot output for trial simulations tab
      output$KMPlot_nonbenefit <- renderPlot({
        res <- simulationResults()
        print(ggarrange(res$pool_survplot_0$plot, res$pool_survplot_0$table, ncol = 1, heights = c(2, 0.55)
        ))
      }, height = function() {
        session$clientData$output_KMPlot_nonbenefit_width * 0.75
      }
      )
      
    #creating clinician tab (patient level decision making) benefit plot output
      output$clin_KMPlot_benefit <- renderPlot({
        res <- simulationResults()
        print(ggarrange(res$clin_survplot_1$plot, res$clin_survplot_1$table, ncol = 1, heights = c(2, 0.55)
        ))
      }, height = function() {
        session$clientData$output_clin_KMPlot_benefit_width * 0.75
      }
      )
      
    #creating clinician tab non-benefit plot output
      output$clin_KMPlot_nonbenefit <- renderPlot({
        res <- simulationResults()
        print(ggarrange(res$clin_survplot_0$plot, res$clin_survplot_0$table, ncol = 1, heights = c(2, 0.55)
        ))
      }, height = function() {
        session$clientData$output_clin_KMPlot_nonbenefit_width * 0.75
      }
      )
   
    #creating results summary paragraph for clinician tab
      output$clintrialSummary <- renderText({
        res <- simulationResults()
        clin_p_1<-ifelse(res$clin_p_1==0,"<0.001",paste0("=",as.character(res$clin_p_1)))
        clin_p_0<-ifelse(res$clin_p_0==0,"<0.001",paste0("=",as.character(res$clin_p_0)))
          paste0("We observe a hazard ratio of ",res$clin_hr_1," (p",clin_p_1,") ",
                    "in the predicted benefit group.","\n", "In other words, the instantaneous risk of death at any given time point for those on DPM is ",
                    res$clin_hr_1," times the risk in the CPM group over the ",res$clin_trial_length," year period. ",
                    "\n","Similarly, the instantaneous risk of death for those on DPM in the predicted non-benefit group is ",
                    res$clin_hr_0," (p",clin_p_0,")",
                    " times the risk of those of CPM. ","\n", "Based on the chosen benefit group of \"",
                    input$clinEC,"\", ",res$clin_pred_ben," of the ",input$clinN," patients were predicted to benefit from DPM and ",
                    res$clin_true_ben," of these patients actually did.\nTrue benefit was defined as the patient's survival increasing by at least 25% and at least 60 days when on DPM compared to CPM. These results are displayed in detail below.\n\n",
                  "To change the way the DPM predicted benefit group is defined, use the drop down menu on the left.")
                 } )
      
      #summary data set download output to CSV
      output$download <- downloadHandler(
        filename = "dpm_summary_data.csv", 
        content = function(fname){
          res <- simulationResults()
          write.csv(res$downdata, fname,row.names = FALSE)
        }
      )

      }
        

shinyApp(ui = ui, server = server)


