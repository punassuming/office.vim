if !has('nvim')
  finish
endif

lua require("office").view_current("xlsx")
