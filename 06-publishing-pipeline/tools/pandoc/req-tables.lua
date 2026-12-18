-- Помечает классом req таблицы требований: в первой ячейке заголовка -- «ID»

function Table(tbl)
  local rows = tbl.head.rows
  if #rows > 0 and #rows[1].cells > 0 then
    if pandoc.utils.stringify(rows[1].cells[1].contents) == "ID" then
      tbl.classes:insert("req")
    end
  end
  return tbl
end
