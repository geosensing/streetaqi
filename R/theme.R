paper_palette <- c(
  muted = "grey55",
  ink = "grey20",
  accent = "#08519C"
)

theme_paper <- function(base_size = 11) {
  ggplot2::theme_minimal(base_size = base_size, base_family = "sans") +
    ggplot2::theme(
      panel.grid.minor = ggplot2::element_blank(),
      panel.grid.major.y = ggplot2::element_blank(),
      strip.text = ggplot2::element_text(face = "bold"),
      plot.caption = ggplot2::element_text(hjust = 0),
      plot.title.position = "plot"
    )
}

save_figure <- function(plot, name, width, height) {
  dir.create("figs", showWarnings = FALSE)
  ggplot2::ggsave(file.path("figs", paste0(name, ".pdf")), plot, width = width, height = height)
}
