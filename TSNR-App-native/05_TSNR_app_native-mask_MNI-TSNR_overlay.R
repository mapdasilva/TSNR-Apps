library(shiny)
library(tidyverse)
library(papayaWidget)
library(RNifti)
library(plotly)

# ---- Outliers - EXCLUSION LIST ----
# Add subject IDs to exclude (WITHOUT "sub-" prefix)
EXCLUDE_SUBJECTS <- c("BSCMR075")  # Add/remove subjects as needed

# ---- data directory ----
preproc_data_dir <- "data_native"

# ---- Generate or update QC_summary_native.csv ----
generate_QC_summary_native <- function() {
  # Auto-discover subjects from data directory
  subject_dirs <- list.dirs(preproc_data_dir, recursive = FALSE, full.names = FALSE)
  subj_list <- gsub("^sub-", "", subject_dirs)
  
  # Apply exclusion list
  subj_list <- setdiff(subj_list, EXCLUDE_SUBJECTS)
  
  message("Found ", length(subj_list), " subjects in ", preproc_data_dir, 
          " (excluding ", length(EXCLUDE_SUBJECTS), " subjects)")
  
  # Check if QC summary already exists
  if (file.exists("QC_summary_native.csv")) {
    existing_qc <- read_csv("QC_summary_native.csv", show_col_types = FALSE) %>%
      filter(!subj %in% EXCLUDE_SUBJECTS)
    already_processed <- existing_qc$subj
    message("Found existing QC_summary_native.csv with ", length(already_processed), " subjects (after exclusions)")
    
    # Find subjects that need processing
    subj_to_process <- setdiff(subj_list, already_processed)
    message("Need to process ", length(subj_to_process), " new subjects")
  } else {
    existing_qc <- tibble()
    subj_to_process <- subj_list
    message("No existing QC summary found. Processing all ", length(subj_to_process), " subjects")
  }
  
  # If nothing to process, return existing data
  if (length(subj_to_process) == 0) {
    message("✓ All subjects already processed!")
    return(existing_qc)
  }
  
  # Process new subjects only
  process_subject <- function(subj) {
    base_path <- file.path(preproc_data_dir, subj)
    
    conf_path  <- file.path(base_path,
                            paste0("sub-", subj, "_task-ISC_desc-confounds_timeseries.tsv"))
    
    tsnr_path  <- file.path(base_path,
                            paste0("sub-", subj,
                                   "_task-ISC_space-MNI152NLin6Asym_res-2_desc-preproc_bold_tsnr.nii.gz"))
    
    dseg_path  <- file.path(base_path,
                            paste0("sub-", subj,
                                   "_space-MNI152NLin6Asym_res-2_dseg.nii.gz"))
    
    missing <- c()
    if (!file.exists(conf_path)) missing <- c(missing, "confounds")
    if (!file.exists(tsnr_path)) missing <- c(missing, "tsnr")
    if (!file.exists(dseg_path)) missing <- c(missing, "dseg")
    
    if (length(missing) > 0) {
      message("⚠ Skipping ", subj, " — missing: ", paste(missing, collapse = ", "))
      return(NULL)
    }
    
    confounds <- read_tsv(conf_path, show_col_types = FALSE)
    mean_FD <- mean(
      as.numeric(na_if(confounds$framewise_displacement, "n/a")),
      na.rm = TRUE
    )
    
    tsnr_img <- readNifti(tsnr_path)
    dseg_img <- readNifti(dseg_path)
    gm_mask <- dseg_img == 1
    mean_TSNR <- mean(tsnr_img[gm_mask], na.rm = TRUE)
    
    tibble(subj = subj, mean_FD = mean_FD, mean_TSNR = mean_TSNR)
  }
  
  new_results <- map_dfr(subj_to_process, process_subject)
  
  # Combine existing and new results
  if (nrow(new_results) > 0) {
    message("✓ Successfully processed ", nrow(new_results), " new subjects")
    combined_results <- bind_rows(existing_qc, new_results)
  } else {
    message("⚠ No new subjects were successfully processed")
    combined_results <- existing_qc
  }
  
  # Write updated QC summary
  write_csv(combined_results, "QC_summary_native.csv")
  message("✓ Updated QC_summary_native.csv (total: ", nrow(combined_results), " subjects)")
  
  combined_results
}

# ---- Generate/update QC summary ----
message("Checking QC_summary_native.csv...")
generate_QC_summary_native()

# ---- list all relevant files recursively ----
files <- list.files(
  "data_native",
  pattern = "sub-.*(desc-(preproc_T1w|brain_mask)|tsnr|carpetplot).*\\.(nii\\.gz|svg)$",
  recursive = TRUE,
  full.names = TRUE
)

message("Found ", length(files), " files in data_native/")

# ---- build dataframe of files ----
df <- tibble(file = files) %>%
  mutate(
    filename = basename(file),
    sub_id = str_extract(filename, "sub-[A-Za-z0-9]+"),
    type = case_when(
      str_detect(filename, "desc-preproc_T1w_subsamp2") ~ "T1w_native",
      str_detect(filename, "desc-brain_mask_subsamp2")  ~ "mask_native",
      str_detect(filename, "space-MNI.*desc-preproc_T1w") ~ "T1w_mni",
      str_detect(filename, "space-MNI.*desc-brain_mask") ~ "mask_mni",
      str_detect(filename, "tsnr")             ~ "tsnr",
      str_detect(filename, "carpetplot")        ~ "svg",
      TRUE ~ NA_character_
    )
  ) %>%
  filter(!is.na(type)) %>%
  select(sub_id, type, file) %>%
  pivot_wider(names_from = type, values_from = file) %>%
  # Filter out excluded subjects
  filter(!gsub("^sub-", "", sub_id) %in% EXCLUDE_SUBJECTS)

message("Subjects with image data (after exclusions): ", nrow(df))

# ---- read QC summary ----
df_qc <- read_csv("QC_summary_native.csv", show_col_types = FALSE) %>%
  mutate(sub_id = paste0("sub-", subj),
         marker_size = 5) %>%
  filter(!subj %in% EXCLUDE_SUBJECTS)

# ---- helper ----
safe_pull <- function(files_row, col) {
  if (col %in% names(files_row)) {
    val <- as.character(files_row[[col]])
    if (length(val) == 1 && !is.na(val) && file.exists(val)) {
      return(val)
    }
  }
  return(NA_character_)
}

# ---- UI ----
ui <- fluidPage(
  
  selectInput("subject", "Choose subject:", choices = df$sub_id),
  
  fluidRow(
    column(6,
           tags$h4("T1w + Brain Mask (Native Space)"),
           papayaOutput('papayaView1', height = "600px"),
           tags$h4("ISC_LOO"),
           tags$p("ISC not available yet.")
    ),
    column(6,
           tags$h4("TSNR (MNI Space)"),
           papayaOutput('papayaView2', height = "600px"),
           tags$h4("FD Mean vs GM TSNR"),
           tags$p("Click on a marker to load that participant's images"),
           plotlyOutput("scatterPlot", height = "550px")
    )
  ),
  
  fluidRow(
    column(12,
           uiOutput("svgImage")
    )
  )
)

# ---- SERVER ----
server <- function(input, output, session) {
  
  shiny::addResourcePath("preproc_svg", normalizePath("data_native"))
  
  observe({
    click_data <- event_data("plotly_click")
    if (!is.null(click_data)) {
      updateSelectInput(session, "subject", selected = click_data$customdata)
    }
  })
  
  # ---- Viewer 1: Native T1w + Native Brain Mask ----
  output$papayaView1 <- renderPapaya({
    req(input$subject)
    files_row <- df %>% filter(sub_id == input$subject)
    
    t1w_file  <- safe_pull(files_row, "T1w_native")
    mask_file <- safe_pull(files_row, "mask_native")
    
    imgs <- na.omit(c(t1w_file, mask_file))
    validate(need(length(imgs) > 0, "No T1w or mask file found for this subject."))
    
    opts <- list(papayaOptions(lut = "Grayscale"))
    if (length(imgs) == 2) {
      opts[[2]] <- papayaOptions(lut = "Red Overlay", alpha = 0.5, min = 0, max = 3)
    }
    
    papaya(
      imgs,
      sync_view = FALSE,
      hide_controls = TRUE,
      option = opts
    )
  })
  
  # ---- Viewer 2: MNI T1w + Masked TSNR ----
  output$papayaView2 <- renderPapaya({
    req(input$subject)
    files_row <- df %>% filter(sub_id == input$subject)
    
    t1w_file  <- safe_pull(files_row, "T1w_mni")
    tsnr_file <- safe_pull(files_row, "tsnr")
    mask_file <- safe_pull(files_row, "mask_mni")
    
    # Mask TSNR to remove zebra pattern outside brain
    if (!is.na(tsnr_file) && !is.na(mask_file)) {
      tsnr_img <- readNifti(tsnr_file)
      mask_img <- readNifti(mask_file)
      tsnr_masked <- tsnr_img
      tsnr_masked[mask_img == 0] <- 0  # ← Remove noise outside brain
      tmp_file <- tempfile(fileext = ".nii.gz")
      writeNifti(tsnr_masked, tmp_file)
      imgs <- c(t1w_file, tmp_file)
    } else {
      imgs <- na.omit(c(t1w_file, tsnr_file))
    }
    
    validate(need(length(imgs) > 0, "No TSNR or MNI T1w file found for this subject."))
    
    papaya(
      imgs,
      sync_view = FALSE,
      hide_controls = TRUE,
      option = list(
        papayaOptions(lut = "Grayscale"),
        papayaOptions(lut = "Spectrum", alpha = 0.7, min = 0, max = 150)
      )
    )
  })
  
  # ---- Scatter plot ----
  output$scatterPlot <- renderPlotly({
    plot_ly(
      df_qc,
      x = ~mean_FD,
      y = ~mean_TSNR,
      type = 'scatter',
      mode = 'markers',
      marker = list(
        size = 12,
        color = ~ifelse(sub_id == input$subject, 'red', 'lightblue'),
        opacity = 0.7
      ),
      text = ~sub_id,
      textposition = 'bottom center',
      hoverinfo = 'text',
      hovertext = ~paste0(
        "Subject: ", sub_id, "<br>",
        "FD Mean: ", round(mean_FD, 3), "<br>",
        "Mean GM TSNR: ", round(mean_TSNR, 1)
      ),
      customdata = ~sub_id
    ) %>%
      layout(
        xaxis = list(title = "FD Mean"),
        yaxis = list(title = "Mean GM TSNR"),
        showlegend = FALSE
      ) %>%
      config(displayModeBar = FALSE)
  })
  
  # ---- SVG carpet plot ----
  output$svgImage <- renderUI({
    sub <- input$subject
    svg_file <- safe_pull(df %>% filter(sub_id == sub), "svg")
    
    if (!is.na(svg_file)) {
      svg_rel <- sub("^.*data_native/", "", svg_file)
      tags$img(src = file.path("preproc_svg", svg_rel),
               style = "width: 100%; height: auto;")
    } else {
      tags$p("No carpet plot available.")
    }
  })
  
}

shinyApp(ui, server)