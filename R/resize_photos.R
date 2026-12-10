# Shrink camera photos before adding them to a post (fast pages, small repo).
# Usage in the RStudio console:
#   source("R/resize_photos.R")
#   resize_photos("C:/Users/you/Pictures/Uganda", "guides/uganda-without-a-tour")
# Needs: install.packages("magick")

resize_photos <- function(from, to, width = 1600, quality = 80) {
  files <- list.files(from, pattern = "\\.(jpe?g|png|heic)$",
                      ignore.case = TRUE, full.names = TRUE)
  dir.create(to, showWarnings = FALSE, recursive = TRUE)
  for (f in files) {
    img <- magick::image_read(f)
    img <- magick::image_orient(img)                     # fix phone rotation
    img <- magick::image_resize(img, paste0(width, "x>")) # only shrink
    img <- magick::image_strip(img)                      # remove GPS/EXIF data
    out <- file.path(to, paste0(tools::file_path_sans_ext(tolower(basename(f))), ".jpg"))
    magick::image_write(img, out, format = "jpeg", quality = quality)
    message("Saved ", out)
  }
  invisible(files)
}
