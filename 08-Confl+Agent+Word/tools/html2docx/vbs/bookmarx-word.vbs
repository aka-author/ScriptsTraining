'===========================================================
' bookmarx-word.vbs — html2docx: part_*, orientation_*, style_*, images, field_*, labels, Fields.Update
' Optional 4th arg: log file (default: <html-dir>\<html-base>.bookmarx.log)
'===========================================================

Option Explicit

Dim gLogPath

Sub LogAppend(line)
  Dim fso, ts
  If Len(gLogPath) = 0 Then Exit Sub
  Set fso = CreateObject("Scripting.FileSystemObject")
  Set ts = fso.OpenTextFile(gLogPath, 8, True)
  ts.WriteLine line
  ts.Close
End Sub

Sub LogMsg(level, msg)
  Dim line
  line = Now & " [" & level & "] " & msg
  WScript.Echo line
  LogAppend line
End Sub

Sub LogOpen(path)
  Dim fso, folder, ts
  Set fso = CreateObject("Scripting.FileSystemObject")
  folder = fso.GetParentFolderName(path)
  If Len(folder) > 0 And Not fso.FolderExists(folder) Then
    fso.CreateFolder folder
  End If
  gLogPath = path
  Set ts = fso.CreateTextFile(path, True)
  ts.Close
  LogMsg "INFO", "Log file: " & path
End Sub

Sub LogClose()
  gLogPath = ""
End Sub

Sub LogFileCheck(label, path)
  Dim fso
  Set fso = CreateObject("Scripting.FileSystemObject")
  If Not fso.FileExists(path) Then
    LogMsg "ERROR", label & " missing: " & path
    WScript.Quit 10
  End If
  LogMsg "INFO", label & " OK size=" & fso.GetFile(path).Size & " path=" & path
End Sub

Function GetArg(i, name)
  If WScript.Arguments.Count <= i Then
    WScript.Echo "Missing argument: " & name
    WScript.Quit 1
  End If
  GetArg = WScript.Arguments(i)
End Function

Function ResolvePath(p)
  Dim fso
  Set fso = CreateObject("Scripting.FileSystemObject")
  If Left(p, 1) = "\" Or InStr(p, ":") > 0 Then
    ResolvePath = fso.GetAbsolutePathName(p)
  Else
    ResolvePath = fso.GetAbsolutePathName(".\" & p)
  End If
End Function

Function DefaultLogPath(htmlFile)
  Dim fso, base
  Set fso = CreateObject("Scripting.FileSystemObject")
  base = fso.GetBaseName(htmlFile)
  DefaultLogPath = fso.BuildPath(fso.GetParentFolderName(htmlFile), base & ".bookmarx.log")
End Function

Function CopyForWordOpen(sourcePath, prefix)
  Dim fso, tempPath
  Set fso = CreateObject("Scripting.FileSystemObject")
  tempPath = fso.BuildPath(fso.GetSpecialFolder(2), prefix & "_" & fso.GetBaseName(sourcePath))
  If LCase(fso.GetExtensionName(sourcePath)) <> "" Then
    tempPath = tempPath & "." & fso.GetExtensionName(sourcePath)
  End If
  fso.CopyFile sourcePath, tempPath, True
  LogMsg "INFO", "Copy for Open (avoid recovery prompt): " & tempPath
  CopyForWordOpen = tempPath
End Function

Function CreateWord()
  Dim w
  LogMsg "INFO", "Word COM: CreateObject(Word.Application) — wait..."
  Set w = CreateObject("Word.Application")
  w.Visible = False
  w.DisplayAlerts = 0
  On Error Resume Next
  w.ScreenUpdating = False
  w.Options.SaveNormalPrompt = False
  w.Options.ConfirmConversions = False
  w.Options.UpdateLinksAtOpen = False
  w.Options.CheckSpellingAsYouType = False
  w.Options.CheckGrammarAsYouType = False
  On Error GoTo 0
  LogMsg "INFO", "Word COM: ready version=" & w.Version
  Set CreateWord = w
End Function

Sub QuitWord(w)
  On Error Resume Next
  w.Quit
  On Error GoTo 0
End Sub

Function OpenDoc(w, path, readOnly)
  LogMsg "INFO", "Documents.Open readOnly=" & readOnly & " path=" & path
  Set OpenDoc = w.Documents.Open(path, False, readOnly)
  LogMsg "INFO", "Documents.Open OK"
End Function

Sub CloseDoc(doc, saveChanges)
  On Error Resume Next
  doc.Close saveChanges
  On Error GoTo 0
End Sub

Sub SaveDocAs(doc, outPath)
  Const wdFormatXMLDocument = 12
  On Error Resume Next
  doc.SaveAs2 outPath, wdFormatXMLDocument
  If Err.Number <> 0 Then
    LogMsg "ERROR", "SaveAs failed: " & outPath & " — " & Err.Description
    WScript.Quit 3
  End If
  On Error GoTo 0
  LogMsg "INFO", "Saved: " & outPath
End Sub

Function IsPartBookmarkName(name)
  IsPartBookmarkName = (Len(name) >= 6 And LCase(Left(name, 5)) = "part_")
End Function

' Closing bookmark names start with "_", which Word treats as hidden:
' Bookmarks.ShowHidden must be True to find them.
Function CloseName(name)
  CloseName = "_" & name
End Function

Function IsServiceBookmarkName(name)
  Dim base
  base = name
  If Left(base, 1) = "_" Then base = Mid(base, 2)
  IsServiceBookmarkName = IsPartBookmarkName(base) Or IsStyleBookmarkOpening(base)
End Function

Function IsStyleBookmarkOpening(name)
  If Len(name) < 7 Then
    IsStyleBookmarkOpening = False
    Exit Function
  End If
  If Left(name, 1) = "_" Then
    IsStyleBookmarkOpening = False
    Exit Function
  End If
  IsStyleBookmarkOpening = (LCase(Left(name, 6)) = "style_")
End Function

Function IsFieldBookmarkOpening(name)
  If Len(name) < 7 Then
    IsFieldBookmarkOpening = False
    Exit Function
  End If
  If Left(name, 1) = "_" Then
    IsFieldBookmarkOpening = False
    Exit Function
  End If
  IsFieldBookmarkOpening = (LCase(Left(name, 6)) = "field_")
End Function

Function IsOrientationBookmark(name)
  If Len(name) < 13 Then
    IsOrientationBookmark = False
    Exit Function
  End If
  If Left(name, 1) = "_" Then
    IsOrientationBookmark = False
    Exit Function
  End If
  IsOrientationBookmark = (LCase(Left(name, 12)) = "orientation_")
End Function

Sub DeleteOrientationBookmark(doc, bmName)
  On Error Resume Next
  If doc.Bookmarks.Exists(bmName) Then doc.Bookmarks(bmName).Delete
  Err.Clear
  On Error GoTo 0
End Sub

Function NormalizeOrientationLabel(text)
  Dim t
  t = text
  t = Replace(t, vbCr, "")
  t = Replace(t, vbLf, "")
  NormalizeOrientationLabel = LCase(Trim(t))
End Function

Function FindEarliestOrientationBookmark(doc, skipped)
  Dim bm, best, bestStart
  Set FindEarliestOrientationBookmark = Nothing
  Set best = Nothing
  bestStart = -1
  For Each bm In doc.Bookmarks
    If IsOrientationBookmark(bm.Name) Then
      If Not skipped.Exists(bm.Name) Then
        If bestStart < 0 Or bm.Range.Start < bestStart Then
          bestStart = bm.Range.Start
          Set best = bm
        End If
      End If
    End If
  Next
  Set FindEarliestOrientationBookmark = best
End Function

Sub ProcessOrientationBookmarks(doc)
  Dim bm, label, insertAt, r, sec, processed, nLandscape, nPortrait, nRemoved, bmName, skipped
  Set skipped = CreateObject("Scripting.Dictionary")
  Const wdSectionBreakNextPage = 2
  Const wdOrientLandscape = 1
  Const wdOrientPortrait = 0

  processed = 0
  nLandscape = 0
  nPortrait = 0
  nRemoved = 0

  On Error Resume Next
  Do
    Set bm = Nothing
    Err.Clear
    Set bm = FindEarliestOrientationBookmark(doc, skipped)
    If Err.Number <> 0 Then
      LogMsg "ERROR", "Orientation: bookmark lookup failed Err=" & Err.Number & " " & Err.Description
      Err.Clear
      Exit Do
    End If
    If bm Is Nothing Then Exit Do

    bmName = bm.Name
    label = NormalizeOrientationLabel(BookmarkLabelText(bm))
    insertAt = bm.Range.Start
    bm.Range.Delete
    DeleteOrientationBookmark doc, bmName
    If doc.Bookmarks.Exists(bmName) Then
      LogMsg "ERROR", "Orientation " & bmName & ": bookmark remained after Range.Delete — forcing Delete"
      DeleteOrientationBookmark doc, bmName
    End If

    If doc.Bookmarks.Exists(bmName) Then
      LogMsg "ERROR", "Orientation " & bmName & ": cannot remove bookmark — skip to avoid loop"
      skipped(bmName) = True
    ElseIf label = "landscape" Or label = "portrait" Then
      Set r = doc.Range(insertAt, insertAt)
      r.InsertBreak wdSectionBreakNextPage
      If Err.Number <> 0 Then
        LogMsg "ERROR", "Orientation " & bmName & " at " & insertAt & ": InsertBreak Err=" & Err.Number & " " & Err.Description
        Err.Clear
      Else
        ' The break occupies insertAt..insertAt+1; the new section starts right after it.
        Set r = doc.Range(insertAt + 1, insertAt + 1)
        Set sec = r.Sections(1)
        If label = "landscape" Then
          sec.PageSetup.Orientation = wdOrientLandscape
          If Err.Number = 0 Then nLandscape = nLandscape + 1
        Else
          sec.PageSetup.Orientation = wdOrientPortrait
          If Err.Number = 0 Then nPortrait = nPortrait + 1
        End If
        If Err.Number <> 0 Then
          LogMsg "ERROR", "Orientation " & bmName & " at " & insertAt & ": PageSetup Err=" & Err.Number & " " & Err.Description
          Err.Clear
        Else
          LogMsg "INFO", "Orientation " & label & " at " & insertAt & " (" & bmName & ")"
        End If
      End If
    Else
      nRemoved = nRemoved + 1
      LogMsg "INFO", "Orientation " & bmName & " at " & insertAt & ": removed (label [" & label & "])"
    End If
    processed = processed + 1
  Loop

  LogMsg "INFO", "Orientation bookmarks processed=" & processed & " breaks landscape=" & nLandscape & " portrait=" & nPortrait & " removed_unknown=" & nRemoved
  On Error GoTo 0
End Sub

Function BookmarkLabelText(bm)
  Dim t
  t = bm.Range.Text
  t = Replace(t, vbCr, "")
  t = Replace(t, vbLf, "")
  BookmarkLabelText = t
End Function

Function PartTemplateSuffix(templatePartName)
  PartTemplateSuffix = Mid(templatePartName, 6)
End Function

Function FindPartHtmlOpeningName(htmlDoc, templatePartName)
  Dim bm, want
  FindPartHtmlOpeningName = ""
  want = PartTemplateSuffix(templatePartName)
  For Each bm In htmlDoc.Bookmarks
    If IsPartBookmarkName(bm.Name) Then
      If BookmarkLabelText(bm) = want Then
        If htmlDoc.Bookmarks.Exists(CloseName(bm.Name)) Then
          FindPartHtmlOpeningName = bm.Name
          Exit Function
        End If
      End If
    End If
  Next
End Function

Function PairRange(doc, name)
  Set PairRange = Nothing
  If Not doc.Bookmarks.Exists(name) Then Exit Function
  If Not doc.Bookmarks.Exists(CloseName(name)) Then Exit Function
  Set PairRange = doc.Range(doc.Bookmarks(name).Range.Start, doc.Bookmarks(CloseName(name)).Range.End)
End Function

Sub CollectTemplateZonePartNames(doc, templateZoneParts)
  Dim bm
  For Each bm In doc.Bookmarks
    If IsPartBookmarkName(bm.Name) Then
      templateZoneParts(bm.Name) = True
    End If
  Next
End Sub

Function IsHtmlAnchorBookmark(name, templateZoneParts)
  Dim base
  If Not IsServiceBookmarkName(name) Then
    IsHtmlAnchorBookmark = False
    Exit Function
  End If
  base = name
  If Left(base, 1) = "_" Then base = Mid(base, 2)
  If templateZoneParts.Exists(base) Then
    IsHtmlAnchorBookmark = False
    Exit Function
  End If
  IsHtmlAnchorBookmark = True
End Function

Function ParagraphWhollyInside(pStart, pEnd, rStart, rEnd)
  ParagraphWhollyInside = (pStart >= rStart And pEnd <= rEnd)
End Function

Sub RemoveServiceLabels(doc, templateZoneParts)
  Dim bm, names(), starts(), ends(), count, i, j, tmp, rng, para, removed, emptied, hasSectionBreak

  On Error Resume Next
  count = 0
  For Each bm In doc.Bookmarks
    If IsHtmlAnchorBookmark(bm.Name, templateZoneParts) Then
      If bm.Range.End > bm.Range.Start Then
        ReDim Preserve names(count)
        ReDim Preserve starts(count)
        ReDim Preserve ends(count)
        names(count) = bm.Name
        starts(count) = bm.Range.Start
        ends(count) = bm.Range.End
        count = count + 1
      End If
    End If
  Next

  For i = 0 To count - 2
    For j = i + 1 To count - 1
      If starts(j) > starts(i) Then
        tmp = starts(i): starts(i) = starts(j): starts(j) = tmp
        tmp = ends(i): ends(i) = ends(j): ends(j) = tmp
        tmp = names(i): names(i) = names(j): names(j) = tmp
      End If
    Next
  Next

  removed = 0
  emptied = 0
  For i = 0 To count - 1
    ' An orientation section break (Chr 12) can end up inside the anchor's range; never delete it.
    Do While starts(i) < ends(i)
      If doc.Range(starts(i), starts(i) + 1).Text <> Chr(12) Then Exit Do
      starts(i) = starts(i) + 1
    Loop
    Do While ends(i) > starts(i)
      If doc.Range(ends(i) - 1, ends(i)).Text <> Chr(12) Then Exit Do
      ends(i) = ends(i) - 1
    Loop
    Set rng = doc.Range(starts(i), ends(i))
    Set para = rng.Paragraphs(1).Range
    ' Section break (Chr 12) ends its paragraph; deleting that paragraph would remove the break.
    hasSectionBreak = (InStr(para.Text, Chr(12)) > 0)
    rng.Delete
    removed = removed + 1
    If Trim(Replace(para.Text, vbCr, "")) = "" Then
      If para.Fields.Count = 0 And Not hasSectionBreak Then
        para.Delete
        emptied = emptied + 1
      End If
    End If
    If Err.Number <> 0 Then
      LogMsg "ERROR", "RemoveServiceLabels " & names(i) & " at " & starts(i) & ": Err=" & Err.Number & " " & Err.Description
      Err.Clear
    End If
  Next
  On Error GoTo 0

  LogMsg "INFO", "Html anchor bookmarks cleared=" & removed & " empty paragraphs removed=" & emptied
End Sub

Sub CollectPartBookmarkNamesDesc(doc, names)
  Dim bm, count, starts(), i, j, tmpN, tmpS
  count = 0
  For Each bm In doc.Bookmarks
    If IsPartBookmarkName(bm.Name) Then
      ReDim Preserve names(count)
      ReDim Preserve starts(count)
      names(count) = bm.Name
      starts(count) = bm.Range.Start
      count = count + 1
      LogMsg "INFO", "Template part bookmark: " & bm.Name & " start=" & bm.Range.Start & " end=" & bm.Range.End
    End If
  Next
  If count = 0 Then
    ReDim names(-1)
    Exit Sub
  End If
  For i = 0 To count - 2
    For j = i + 1 To count - 1
      If starts(j) > starts(i) Then
        tmpS = starts(i)
        starts(i) = starts(j)
        starts(j) = tmpS
        tmpN = names(i)
        names(i) = names(j)
        names(j) = tmpN
      End If
    Next
  Next
  LogMsg "INFO", "Insert order (desc): " & Join(names, ", ")
End Sub

Sub PastePartFromHtmlDoc(htmlDoc, doc, partName)
  Dim insertStart, insertEnd, src, rng, htmlOpenName

  On Error Resume Next

  If Not doc.Bookmarks.Exists(partName) Then
    LogMsg "WARN", "Part " & partName & ": no bookmark in template — skip"
    Exit Sub
  End If

  htmlOpenName = FindPartHtmlOpeningName(htmlDoc, partName)
  If Len(htmlOpenName) = 0 Then
    LogMsg "WARN", "Part " & partName & ": no HTML pair with label [" & PartTemplateSuffix(partName) & "] — skip"
    Exit Sub
  End If

  Set src = PairRange(htmlDoc, htmlOpenName)
  If src Is Nothing Then
    LogMsg "WARN", "Part " & partName & ": incomplete HTML pair " & htmlOpenName & "/" & CloseName(htmlOpenName) & " — skip"
    Exit Sub
  End If

  insertStart = doc.Bookmarks(partName).Range.Start
  insertEnd = doc.Bookmarks(partName).Range.End
  LogMsg "INFO", "Part " & partName & ": HTML " & htmlOpenName & " src " & src.Start & ".." & src.End & " -> target " & insertStart & ".." & insertEnd

  If src.End <= src.Start Then
    LogMsg "WARN", "Part " & partName & ": empty source range — skip"
    Exit Sub
  End If

  If insertEnd > insertStart Then
    If doc.Range(insertEnd - 1, insertEnd).Text = vbCr And src.Characters.Last.Text <> vbCr Then
      insertEnd = insertEnd - 1
      LogMsg "INFO", "Part " & partName & ": template paragraph mark kept, target " & insertStart & ".." & insertEnd
    End If
  End If

  Set rng = doc.Range(insertStart, insertEnd)
  rng.FormattedText = src.FormattedText
  If Err.Number <> 0 Then
    LogMsg "ERROR", "Part " & partName & ": insert failed Err=" & Err.Number & " " & Err.Description
    Err.Clear
    Exit Sub
  End If

  LogMsg "INFO", "Part " & partName & ": insert OK"
End Sub

'-----------------------------------------------------------
' Style bookmarks
'-----------------------------------------------------------

Const wdStyleTypeParagraph = 1
Const wdStyleTypeCharacter = 2
Const wdStyleTypeTable = 3
Const wdMainTextStory = 1
Const wdFieldEmpty = -1

Function TryGetStyle(doc, styleName)
  Dim st
  On Error Resume Next
  Set st = doc.Styles(styleName)
  If Err.Number <> 0 Then
    Set st = Nothing
    Err.Clear
  End If
  On Error GoTo 0
  Set TryGetStyle = st
End Function

Sub ApplyStyleAtBookmark(doc, bmName, applied, failed)
  Dim st, styleName, rng, p, openStart, openEnd, closeStart, closeEnd, pStart, pEnd, applyRng, tblCount

  On Error Resume Next

  Set rng = PairRange(doc, bmName)
  If rng Is Nothing Then
    LogMsg "WARN", "Style " & bmName & ": no bookmark pair " & bmName & "/" & CloseName(bmName) & " — skip"
    failed = failed + 1
    Exit Sub
  End If

  openStart = doc.Bookmarks(bmName).Range.Start
  openEnd = doc.Bookmarks(bmName).Range.End
  closeStart = doc.Bookmarks(CloseName(bmName)).Range.Start
  closeEnd = doc.Bookmarks(CloseName(bmName)).Range.End

  styleName = BookmarkLabelText(doc.Bookmarks(bmName))
  Set st = TryGetStyle(doc, styleName)
  If st Is Nothing Then
    LogMsg "WARN", "Style " & bmName & ": no style [" & styleName & "] in document — skip"
    failed = failed + 1
    Exit Sub
  End If

  Select Case st.Type
    Case wdStyleTypeParagraph
      For Each p In rng.Paragraphs
        pStart = p.Range.Start
        pEnd = p.Range.End
        If Not ParagraphWhollyInside(pStart, pEnd, openStart, openEnd) And Not ParagraphWhollyInside(pStart, pEnd, closeStart, closeEnd) Then
          p.Range.Style = st
        End If
      Next
    Case wdStyleTypeCharacter
      If closeStart > openEnd Then
        Set applyRng = doc.Range(openEnd, closeStart)
        applyRng.Style = st
      End If
    Case wdStyleTypeTable
      tblCount = rng.Tables.Count
      If tblCount <> 1 Then
        LogMsg "WARN", "Style " & bmName & " [" & styleName & "]: table style needs exactly one table in range, found " & tblCount & " — skip"
        failed = failed + 1
        Exit Sub
      End If
      rng.Tables(1).Style = st
    Case Else
      LogMsg "WARN", "Style " & bmName & ": unsupported style type " & st.Type & " — skip"
      failed = failed + 1
      Exit Sub
  End Select

  If Err.Number <> 0 Then
    LogMsg "ERROR", "Style " & bmName & " [" & styleName & "]: apply failed Err=" & Err.Number & " " & Err.Description
    Err.Clear
    failed = failed + 1
    Exit Sub
  End If

  applied = applied + 1
End Sub

Sub ProcessStyleBookmarks(doc)
  Dim bm, names(), count, i, applied, failed

  count = 0
  On Error Resume Next
  For Each bm In doc.Bookmarks
    If bm.Range.StoryType = wdMainTextStory Then
      If IsStyleBookmarkOpening(bm.Name) Then
        ReDim Preserve names(count)
        names(count) = bm.Name
        count = count + 1
      End If
    End If
  Next
  Err.Clear
  On Error GoTo 0

  LogMsg "INFO", "Style bookmarks found: " & count

  applied = 0
  failed = 0
  For i = 0 To count - 1
    ApplyStyleAtBookmark doc, names(i), applied, failed
  Next

  LogMsg "INFO", "Style bookmarks applied=" & applied & " skipped=" & failed
End Sub

'-----------------------------------------------------------
' Word fields (field_* bookmarks)
'-----------------------------------------------------------

Sub CollectFieldBookmarkNamesDesc(doc, names)
  Dim bm, count, starts(), i, j, tmpN, tmpS
  count = 0
  For Each bm In doc.Bookmarks
    If bm.Range.StoryType = wdMainTextStory Then
      If IsFieldBookmarkOpening(bm.Name) Then
        ReDim Preserve names(count)
        ReDim Preserve starts(count)
        names(count) = bm.Name
        starts(count) = bm.Range.Start
        count = count + 1
      End If
    End If
  Next
  If count = 0 Then
    ReDim names(-1)
    Exit Sub
  End If
  For i = 0 To count - 2
    For j = i + 1 To count - 1
      If starts(j) > starts(i) Then
        tmpS = starts(i)
        starts(i) = starts(j)
        starts(j) = tmpS
        tmpN = names(i)
        names(i) = names(j)
        names(j) = tmpN
      End If
    Next
  Next
End Sub

Sub InsertFieldAtBookmark(doc, bmName, inserted, failed)
  Dim bm, fieldCode, rng

  On Error Resume Next

  If Not doc.Bookmarks.Exists(bmName) Then
    LogMsg "WARN", "Field " & bmName & ": bookmark missing — skip"
    failed = failed + 1
    Exit Sub
  End If

  Set bm = doc.Bookmarks(bmName)
  fieldCode = BookmarkLabelText(bm)
  If Len(fieldCode) = 0 Then
    LogMsg "WARN", "Field " & bmName & ": empty field code — skip"
    failed = failed + 1
    Exit Sub
  End If

  Set rng = bm.Range.Duplicate
  doc.Fields.Add rng, wdFieldEmpty, fieldCode, True
  If Err.Number <> 0 Then
    LogMsg "ERROR", "Field " & bmName & " [" & fieldCode & "]: insert failed Err=" & Err.Number & " " & Err.Description
    Err.Clear
    failed = failed + 1
    Exit Sub
  End If

  If doc.Bookmarks.Exists(bmName) Then doc.Bookmarks(bmName).Delete
  If Err.Number <> 0 Then
    LogMsg "ERROR", "Field " & bmName & ": bookmark delete failed Err=" & Err.Number & " " & Err.Description
    Err.Clear
    failed = failed + 1
    Exit Sub
  End If

  LogMsg "INFO", "Field " & bmName & " inserted: " & fieldCode
  inserted = inserted + 1
  On Error GoTo 0
End Sub

Sub ProcessFieldBookmarks(doc)
  Dim names(), i, inserted, failed, found

  ReDim names(-1)
  CollectFieldBookmarkNamesDesc doc, names
  found = 0
  If UBound(names) >= 0 Then found = UBound(names) + 1
  LogMsg "INFO", "Field bookmarks found: " & found

  inserted = 0
  failed = 0
  If found > 0 Then
    For i = 0 To UBound(names)
      InsertFieldAtBookmark doc, names(i), inserted, failed
    Next
  End If

  LogMsg "INFO", "Field bookmarks inserted=" & inserted & " failed=" & failed
End Sub

Sub UpdateAllDocumentFields(doc)
  Dim story

  On Error Resume Next
  LogMsg "INFO", "Document.Fields.Count=" & doc.Fields.Count
  For Each story In doc.StoryRanges
    Do While Not story Is Nothing
      story.Fields.Update
      If Err.Number <> 0 Then
        LogMsg "ERROR", "Fields.Update: Err=" & Err.Number & " " & Err.Description
        Err.Clear
      End If
      Set story = story.NextStoryRange
    Loop
  Next
  On Error GoTo 0
  LogMsg "INFO", "Document fields update pass done"
End Sub

'-----------------------------------------------------------
' Inline images (<img> -> InlineShape)
'-----------------------------------------------------------

Const wdPrintView = 3
Const wdCollapseStart = 1
Const wdCollapseEnd = 0
Const wdVerticalPositionRelativeToPage = 6
Const wdActiveEndSectionNumber = 2
Const wdHeaderFooterPrimary = 1
Const wdInlineShapePicture = 3
Const wdInlineShapeLinkedPicture = 4
Const wdInlineShapeGraphic = 17
Const wdInlineShapeLinkedGraphic = 18
Const msoTrue = -1
Const msoScaleFromTopLeft = 0
Const wdCaptionReserveBelowPicturePt = 80.5

Function MmToPoints(mm)
  MmToPoints = mm * 72 / 25.4
End Function

Function MinSingle(a, b)
  If a < b Then MinSingle = a Else MinSingle = b
End Function

Function IsPictureInlineShape(ish)
  Select Case ish.Type
    Case wdInlineShapePicture, wdInlineShapeLinkedPicture, wdInlineShapeLinkedGraphic, wdInlineShapeGraphic
      IsPictureInlineShape = True
    Case Else
      IsPictureInlineShape = False
  End Select
End Function

Sub ScaleInlinePictureUniform(ish, scale)
  Dim pct
  pct = scale * 100
  ish.LockAspectRatio = msoTrue
  ish.ScaleHeight pct, msoTrue, msoScaleFromTopLeft
End Sub

Function RangeLineBottomOnPage(rng)
  Dim d, y0, fs
  Set d = rng.Duplicate
  If d.End <= d.Start Then
    RangeLineBottomOnPage = 0
    Exit Function
  End If
  d.Collapse wdCollapseEnd
  If d.End > d.Start Then d.MoveStart 1, -1
  y0 = d.Information(wdVerticalPositionRelativeToPage)
  fs = d.Font.Size
  If fs < 1 Then fs = 11
  RangeLineBottomOnPage = y0 + fs * 1.15
End Function

Sub HeaderFooterExtentsOnPage(sec, ByRef areaTop, ByRef areaBottom)
  Dim ps, hdr, ftr, d, hdrBottom, ftrTop
  Set ps = sec.PageSetup
  areaTop = ps.TopMargin
  areaBottom = ps.PageHeight - ps.BottomMargin

  Set hdr = sec.Headers(wdHeaderFooterPrimary)
  If hdr.Range.End > hdr.Range.Start + 1 Then
    hdrBottom = RangeLineBottomOnPage(hdr.Range)
    If hdrBottom > areaTop Then areaTop = hdrBottom
  End If

  Set ftr = sec.Footers(wdHeaderFooterPrimary)
  If ftr.Range.End > ftr.Range.Start + 1 Then
    Set d = ftr.Range.Duplicate
    d.Collapse wdCollapseStart
    ftrTop = d.Information(wdVerticalPositionRelativeToPage)
    If ftrTop > 0 And ftrTop < areaBottom Then areaBottom = ftrTop
  End If
End Sub

Sub ComputeSectionImageBounds(doc, secIndex, ByRef maxW, ByRef maxH)
  Dim ps, gutter, inset, areaW, areaH, hdrBottom, ftrTop, gutterOnTop
  Set ps = doc.Sections(secIndex).PageSetup
  inset = MmToPoints(5)
  gutter = ps.Gutter
  gutterOnTop = False
  On Error Resume Next
  gutterOnTop = ps.GutterOnTop
  If Err.Number <> 0 Then Err.Clear
  On Error GoTo 0
  If gutterOnTop Then gutter = 0
  areaW = ps.PageWidth - ps.LeftMargin - ps.RightMargin - gutter
  HeaderFooterExtentsOnPage doc.Sections(secIndex), hdrBottom, ftrTop
  areaH = ftrTop - hdrBottom
  If areaW < inset * 2 Then areaW = 0 Else areaW = areaW - inset * 2
  If areaH < inset * 2 Then areaH = 0 Else areaH = areaH - inset * 2
  areaH = areaH - wdCaptionReserveBelowPicturePt
  If areaH < 0 Then areaH = 0
  maxW = areaW
  maxH = areaH
End Sub

Sub LogSectionImageBounds(doc, secIndex, maxW, maxH)
  Dim ps, areaTop, areaBottom, gutter
  Set ps = doc.Sections(secIndex).PageSetup
  gutter = ps.Gutter
  HeaderFooterExtentsOnPage doc.Sections(secIndex), areaTop, areaBottom
  LogMsg "INFO", "Images section " & secIndex & ": PageWidth=" & ps.PageWidth & " PageHeight=" & ps.PageHeight _
    & " TopMargin=" & ps.TopMargin & " BottomMargin=" & ps.BottomMargin _
    & " LeftMargin=" & ps.LeftMargin & " RightMargin=" & ps.RightMargin & " Gutter=" & gutter _
    & " areaTop=" & Round(areaTop, 2) & " areaBottom=" & Round(areaBottom, 2) _
    & " insetMm=5 captionReservePt=" & wdCaptionReserveBelowPicturePt _
    & " maxWidth=" & Round(maxW, 2) & " maxHeight=" & Round(maxH, 2)
End Sub

Sub FitInlineImages(doc)
  Dim ish, secNum, boundsCache, loggedSecs, maxW, maxH, oldW, oldH, scale, resized, bounds

  On Error Resume Next
  If Not doc.ActiveWindow Is Nothing Then doc.ActiveWindow.View.Type = wdPrintView
  Err.Clear
  On Error GoTo 0

  Set boundsCache = CreateObject("Scripting.Dictionary")
  Set loggedSecs = CreateObject("Scripting.Dictionary")
  resized = 0

  For Each ish In doc.InlineShapes
    If IsPictureInlineShape(ish) Then
      On Error Resume Next
      secNum = ish.Range.Information(wdActiveEndSectionNumber)
      If Err.Number <> 0 Then
        LogMsg "ERROR", "Inline image: section lookup failed type=" & ish.Type & " Err=" & Err.Number & " " & Err.Description
        Err.Clear
        On Error GoTo 0
      Else
        On Error GoTo 0
        If secNum >= 1 Then
          If Not boundsCache.Exists(secNum) Then
            ComputeSectionImageBounds doc, secNum, maxW, maxH
            boundsCache(secNum) = Array(maxW, maxH)
            If Not loggedSecs.Exists(secNum) Then
              LogSectionImageBounds doc, secNum, maxW, maxH
              loggedSecs(secNum) = True
            End If
          End If

          bounds = boundsCache(secNum)
          maxW = bounds(0)
          maxH = bounds(1)
          If maxW <= 0 Or maxH <= 0 Then
            LogMsg "WARN", "Inline image: section " & secNum & " has no drawable area — skip"
          Else
            oldW = ish.Width
            oldH = ish.Height
            If oldW > maxW Or oldH > maxH Then
              scale = MinSingle(maxW / oldW, maxH / oldH)
              If scale < 1 Then
                On Error Resume Next
                ScaleInlinePictureUniform ish, scale
                If Err.Number <> 0 Then
                  Err.Clear
                  ish.LockAspectRatio = msoTrue
                  ish.Height = oldH * scale
                End If
                On Error GoTo 0
                LogMsg "INFO", "Inline image resized type=" & ish.Type & ": " & Round(oldW, 2) & "x" & Round(oldH, 2) _
                  & " -> " & Round(ish.Width, 2) & "x" & Round(ish.Height, 2) & " (section " & secNum & ")"
                resized = resized + 1
              End If
            End If
          End If
        End If
      End If
    End If
  Next

  LogMsg "INFO", "Inline images resized=" & resized
End Sub

Sub InsertPartsOnly(htmlDoc, doc)
  Dim names(), i, bmName
  ReDim names(-1)
  CollectPartBookmarkNamesDesc doc, names
  If UBound(names) < 0 Then
    LogMsg "WARN", "No part_* bookmarks in template — nothing to insert"
    Exit Sub
  End If
  For i = 0 To UBound(names)
    bmName = names(i)
    PastePartFromHtmlDoc htmlDoc, doc, bmName
  Next
End Sub

'--- MAIN ---
Dim htmlPath, inDocx, outDocx, logPath, w, doc, htmlDoc, workDocx, workHtml, templateZoneParts

WScript.Echo "bookmarx | host: " & WScript.FullName

htmlPath = ResolvePath(GetArg(0, "HTML file"))
If WScript.Arguments.Count > 3 Then
  logPath = ResolvePath(GetArg(3, "Log file"))
Else
  logPath = DefaultLogPath(htmlPath)
End If
LogOpen logPath

inDocx   = ResolvePath(GetArg(1, "Input DOCX"))
outDocx  = ResolvePath(GetArg(2, "Output DOCX"))
LogMsg "INFO", "bookmarx start"
LogMsg "INFO", "HTML=" & htmlPath
LogMsg "INFO", "Template=" & inDocx
LogMsg "INFO", "Output=" & outDocx

LogFileCheck "HTML", htmlPath
LogFileCheck "Template", inDocx

Set w = CreateWord()
workDocx = CopyForWordOpen(inDocx, "bookmarx_tpl")
workHtml = CopyForWordOpen(htmlPath, "bookmarx_html")
Set doc = OpenDoc(w, workDocx, False)
Set htmlDoc = OpenDoc(w, workHtml, True)
doc.Bookmarks.ShowHidden = True
htmlDoc.Bookmarks.ShowHidden = True
LogMsg "INFO", "Template+HTML opened from TEMP copies (same flow as PasteHtmlIntoDoc)"

Set templateZoneParts = CreateObject("Scripting.Dictionary")
CollectTemplateZonePartNames doc, templateZoneParts

LogMsg "INFO", "InsertPartsOnly begin"
On Error Resume Next
InsertPartsOnly htmlDoc, doc
If Err.Number <> 0 Then
  LogMsg "ERROR", "InsertPartsOnly aborted Err=" & Err.Number & " " & Err.Description & " — output still saved"
  Err.Clear
End If
On Error GoTo 0
LogMsg "INFO", "InsertPartsOnly end"
CloseDoc htmlDoc, False

LogMsg "INFO", "ProcessOrientationBookmarks begin"
On Error Resume Next
ProcessOrientationBookmarks doc
If Err.Number <> 0 Then
  LogMsg "ERROR", "ProcessOrientationBookmarks aborted Err=" & Err.Number & " " & Err.Description & " — output still saved"
  Err.Clear
End If
On Error GoTo 0
LogMsg "INFO", "ProcessOrientationBookmarks end"

LogMsg "INFO", "ProcessStyleBookmarks begin"
On Error Resume Next
ProcessStyleBookmarks doc
If Err.Number <> 0 Then
  LogMsg "ERROR", "ProcessStyleBookmarks aborted Err=" & Err.Number & " " & Err.Description & " — output still saved"
  Err.Clear
End If
On Error GoTo 0
LogMsg "INFO", "ProcessStyleBookmarks end"

LogMsg "INFO", "FitInlineImages begin"
On Error Resume Next
FitInlineImages doc
If Err.Number <> 0 Then
  LogMsg "ERROR", "FitInlineImages aborted Err=" & Err.Number & " " & Err.Description & " — output still saved"
  Err.Clear
End If
On Error GoTo 0
LogMsg "INFO", "FitInlineImages end"

LogMsg "INFO", "ProcessFieldBookmarks begin"
On Error Resume Next
ProcessFieldBookmarks doc
If Err.Number <> 0 Then
  LogMsg "ERROR", "ProcessFieldBookmarks aborted Err=" & Err.Number & " " & Err.Description & " — output still saved"
  Err.Clear
End If
On Error GoTo 0
LogMsg "INFO", "ProcessFieldBookmarks end"

RemoveServiceLabels doc, templateZoneParts

LogMsg "INFO", "UpdateAllDocumentFields begin"
On Error Resume Next
UpdateAllDocumentFields doc
If Err.Number <> 0 Then
  LogMsg "ERROR", "UpdateAllDocumentFields aborted Err=" & Err.Number & " " & Err.Description & " — output still saved"
  Err.Clear
End If
On Error GoTo 0
LogMsg "INFO", "UpdateAllDocumentFields end"

SaveDocAs doc, outDocx
CloseDoc doc, False
LogMsg "INFO", "Word COM: Quit"
QuitWord w
On Error Resume Next
CreateObject("Scripting.FileSystemObject").DeleteFile workHtml
CreateObject("Scripting.FileSystemObject").DeleteFile workDocx
On Error GoTo 0

LogMsg "INFO", "bookmarx done"
LogClose
