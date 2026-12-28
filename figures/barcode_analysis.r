#create chord diagram for barcode analysis

#load required libraries
install.packages("circlize", repos = "https://cloud.r-project.org")
install.packages("readxl", repos = "https://cloud.r-project.org")
library(circlize)
library(readxl)

#read in the data
df <- read_excel("~/Git/Bodhi_Genomics/data/raw/BarcodeMatrix.xlsx")
mat <- as.data.frame(df)
rownames(mat) <- mat[[1]]   # first column becomes row names
mat <- mat[,-1]             # remove first column
mat <- as.matrix(mat)       # convert to matrix


# Create chord diagram and save as PNG

png("chord_diagram.png",
    width = 1200,
    height = 1200,
    res = 150)

circos.clear()
circos.par(gap.degree = 8)

chordDiagram(
  mat,
  annotationTrack = "grid",
  preAllocateTracks = list(track.height = 0.08),
  transparency = 0.3
)

# Add labels
circos.trackPlotRegion(
  track.index = 1,
  panel.fun = function(x, y) {

    sector <- get.cell.meta.data("sector.index")
    xlim <- get.cell.meta.data("xlim")

    circos.text(
      x = mean(xlim),
      y = 1.15,
      labels = sector,
      facing = "bending.outside",
      niceFacing = TRUE,
      cex = 0.8
    )
  },
  bg.border = NA
)

# Close PNG device and save image
dev.off()

# Clear circos plotting parameters
circos.clear()

# Display chord diagram
circos.clear()
circos.par(gap.degree = 8)

chordDiagram(
  mat,
  annotationTrack = "grid",
  preAllocateTracks = list(track.height = 0.08),
  transparency = 0.3
)

circos.trackPlotRegion(
  track.index = 1,
  panel.fun = function(x, y) {
    sector <- get.cell.meta.data("sector.index")
    xlim <- get.cell.meta.data("xlim")

    circos.text(
      x = mean(xlim),
      y = 1.15,
      labels = sector,
      facing = "bending.outside",
      niceFacing = TRUE,
      cex = 0.8
    )
  },
  bg.border = NA
)


r
# Save chord diagram
png("chord_diagram.png",
    width = 1600,
    height = 1600,
    res = 200)

circos.clear()
circos.par(gap.degree = 8)

chordDiagram(
  mat,
  annotationTrack = "grid",
  preAllocateTracks = list(track.height = 0.08),
  transparency = 0.3
)

circos.trackPlotRegion(
  track.index = 1,
  panel.fun = function(x, y) {
    sector <- get.cell.meta.data("sector.index")
    xlim <- get.cell.meta.data("xlim")

    circos.text(
      x = mean(xlim),
      y = 1.15,
      labels = sector,
      facing = "bending.outside",
      niceFacing = TRUE,
      cex = 0.8
    )
  },
  bg.border = NA
)

dev.off()
circos.clear()

# Open the image
browseURL(normalizePath("chord_diagram.png"))
