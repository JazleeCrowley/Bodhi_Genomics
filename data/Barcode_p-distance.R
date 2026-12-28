r
############################################################
# GENETIC DISTANCE PCoA ANALYSIS
# MEGA X P-distance matrix
# 140 DNA sequence samples
############################################################

# 1. INSTALL AND LOAD PACKAGES
############################################################

if (!requireNamespace("ggplot2", quietly = TRUE)) {
  install.packages("ggplot2")
}

library(ggplot2)


# 2. IMPORT MEGA X DISTANCE MATRIX
############################################################

file_path <- "/Users/jazleecrowley/Git/Bodhi_Genomics/data/MEGA-p-distance.csv"

raw_data <- read.csv(
  file_path,
  row.names = 1,
  check.names = FALSE,
  stringsAsFactors = FALSE
)

# Convert to numeric matrix
distance_matrix <- as.matrix(raw_data)
storage.mode(distance_matrix) <- "numeric"

# Preserve sample names
sample_names <- rownames(distance_matrix)


# 3. RECONSTRUCT THE HALF-MATRIX
############################################################

# MEGA exports one triangular half of the distance matrix.
# Copy lower triangle into upper triangle.

D <- distance_matrix

D[upper.tri(D)] <- t(D)[upper.tri(D)]

# Set diagonal to zero
diag(D) <- 0

# Restore sample names
rownames(D) <- sample_names
colnames(D) <- sample_names


# 4. CHECK MATRIX QUALITY
############################################################

cat("\n--- MATRIX QUALITY CHECK ---\n")

cat("Number of samples:", nrow(D), "\n")

cat("Missing values:", sum(is.na(D)), "\n")

cat("Infinite values:", sum(is.infinite(D)), "\n")

cat("Symmetrical matrix:",
    isTRUE(all.equal(D, t(D))), "\n")

cat("Diagonal contains zeros:",
    all(diag(D) == 0), "\n")

# Stop if missing or infinite values remain
if (any(!is.finite(D))) {
  stop("Distance matrix still contains missing or infinite values.")
}

# Check for negative distances
if (any(D < 0)) {
  stop("Negative distances detected. Check the MEGA export.")
}

# Stop if the matrix is not symmetrical
if (!isTRUE(all.equal(D, t(D)))) {
  stop("Distance matrix is not symmetrical.")
}


# 5. PERFORM PRINCIPAL COORDINATE ANALYSIS (PCoA)
############################################################

pcoa <- cmdscale(
  as.dist(D),
  k = 2,
  eig = TRUE,
  add = FALSE
)

# Extract coordinates
pcoa_data <- data.frame(
  Sample = sample_names,
  PCoA1 = pcoa$points[, 1],
  PCoA2 = pcoa$points[, 2]
)


# 6. CALCULATE PERCENTAGE OF VARIATION
############################################################

eigenvalues <- pcoa$eig

# Account for negative eigenvalues
positive_eigenvalues <- eigenvalues[eigenvalues > 0]

variance_percent <- (
  positive_eigenvalues /
  sum(positive_eigenvalues)
) * 100

# Percentage explained by first two axes
PCoA1_percent <- variance_percent[1]
PCoA2_percent <- variance_percent[2]

cat("\n--- PCoA RESULTS ---\n")

cat("PCoA 1 variation:",
    round(PCoA1_percent, 2), "%\n")

cat("PCoA 2 variation:",
    round(PCoA2_percent, 2), "%\n")


# 7. CREATE PCoA FIGURE
############################################################

p <- ggplot(
  pcoa_data,
  aes(x = PCoA1, y = PCoA2)
) +

  geom_point(
    size = 3,
    color = "steelblue",
    alpha = 0.85
  ) +

  geom_text(
    aes(label = Sample),
    size = 2.5,
    vjust = -0.7,
    check_overlap = TRUE
  ) +

  labs(
    title = "Genetic Distance PCoA of Ficus religiosa",
    subtitle = "MEGA X P-distance analysis",
    x = paste0(
      "PCoA 1 (",
      round(PCoA1_percent, 2),
      "%)"
    ),
    y = paste0(
      "PCoA 2 (",
      round(PCoA2_percent, 2),
      "%)"
    )
  ) +

  theme_classic() +

  theme(
    plot.title = element_text(
      size = 16,
      face = "bold"
    ),
    plot.subtitle = element_text(
      size = 11
    ),
    axis.title = element_text(
      size = 12
    ),
    axis.text = element_text(
      size = 10
    )
  )

###creating colors for the groups

# Identify four groups using hierarchical clustering
hc <- hclust(as.dist(D), method = "ward.D2")

# Assign samples to four clusters
pcoa_data$Group <- factor(
  cutree(hc, k = 4)
)

library(ggplot2)

# Create PCoA plot with four colored groups

p <- ggplot(
  pcoa_data,
  aes(x = PCoA1, y = PCoA2, color = Group)
) +

  geom_point(
    size = 3.5,
    alpha = 0.85
  ) +

  scale_color_manual(
    values = c(
      "1" = "#43db21",
      "2" = "#d5c125",
      "3" = "#3c1ee5",
      "4" = "#7E6148"
    ),
    name = "Haplotype"
  ) +

  labs(
    title = "Genetic Distance PCoA of Ficus religiosa",
    subtitle = "Four genetic clusters among 140 samples",
    x = paste0(
      "PCoA 1 (",
      round(PCoA1_percent, 2),
      "%)"
    ),
    y = paste0(
      "PCoA 2 (",
      round(PCoA2_percent, 2),
      "%)"
    )
  ) +

  theme_classic() +

  theme(
    plot.title = element_text(
      size = 16,
      face = "bold"
    ),
    axis.title = element_text(size = 12),
    legend.title = element_text(face = "bold"),
    legend.position = "right"
  )

# Display plot
print(p)

# Save figure
ggsave(
  "Four_Group_PCoA.png",
  plot = p,
  width = 10,
  height = 8,
  dpi = 300
)

# 8. DISPLAY FIGURE
############################################################

print(p)


# 9. SAVE HIGH-RESOLUTION FIGURE
############################################################

ggsave(
  filename = "Genetic_Distance_PCoA.png",
  plot = p,
  width = 10,
  height = 8,
  dpi = 300
)

# Save PDF version
ggsave(
  filename = "Genetic_Distance_PCoA.pdf",
  plot = p,
  width = 10,
  height = 8
)


# 10. EXPORT PCoA COORDINATES
############################################################

write.csv(
  pcoa_data,
  "PCoA_Sample_Coordinates.csv",
  row.names = FALSE
)

cat("\nAnalysis complete!\n")
cat("PCoA figure saved as PNG and PDF.\n")
cat("Sample coordinates exported to CSV.\n")

