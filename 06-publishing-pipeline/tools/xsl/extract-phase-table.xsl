<?xml version="1.0" encoding="UTF-8"?>
<!-- 
    Извлечение таблицы стадий проекта из договора на создание АС    
-->
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"
    xmlns:xs="http://www.w3.org/2001/XMLSchema" xmlns:local="http://local.functions" version="2.0"
    exclude-result-prefixes="w xs local">


    <!-- Выводить будем текст в UTF-8 -->
    <xsl:output method="text" encoding="UTF-8"/>


    <!-- 
        Запросы к таблице
    -->

    <!-- Текст в ячейке -->
    
    <xsl:function name="local:cellText" as="xs:string">
        
        <xsl:param name="tc" as="element(w:tc)"/>
  
        <!-- Вытаскиваем и сцепляем весь текст внутри ячейки -->
        <xsl:sequence select="string-join($tc//w:t, '')"/>
        
    </xsl:function>


    <!-- Подсчет количества колонок в таблице -->

    <xsl:function name="local:countCols" as="xs:integer">
        
        <xsl:param name="table" as="element(w:tbl)"/>
        
        <xsl:sequence select="count($table/w:tr[1]/w:tc)"/>
        
    </xsl:function>


    <!-- Текст ячейки таблице по координатам -->

    <xsl:function name="local:cellTextRC" as="xs:string">
        
        <xsl:param name="table" as="element(w:tbl)"/>
        
        <xsl:param name="rowIndex" as="xs:integer"/>
        
        <xsl:param name="colIndex" as="xs:integer"/>
        
        <xsl:sequence select="local:cellText($table/w:tr[$rowIndex]/w:tc[$colIndex])"/>
        
    </xsl:function>


    <!-- Распознавание таблицы стадий проекта -->
    
    <xsl:function name="local:isProjectPhasesTable" as="xs:boolean">
        
        <xsl:param name="table" as="element(w:tbl)"/>
        
        <xsl:sequence select="
                local:countCols($table) = 3
                and local:cellTextRC($table, 1, 1) = 'Стадия'
                and local:cellTextRC($table, 1, 2) = 'Исполнитель'
                and local:cellTextRC($table, 1, 3) = 'Заказчик'"/>
        
    </xsl:function>


    <!-- 
        Формирование таблицы в Markdown
    -->

    <!-- Перевод строки в Markdown -->
    
    <xsl:template name="newLine">
        <xsl:text>&#13;&#10;</xsl:text>
    </xsl:template>


    <!-- Экранирование палок в ячейках -->

    <xsl:function name="local:escapeForMarkdown" as="xs:string">
        
        <xsl:param name="s" as="xs:string"/>
        
        <!-- Переводы строк - в пробел, чтобы не разорвать строку pipe-таблицы -->        
        <xsl:variable name="stage01" select="replace($s, codepoints-to-string((13)), ' ')"/>        
        <xsl:variable name="stage02" select="replace($stage01, codepoints-to-string((10)), ' ')"/>

        <!-- Экранирование: сначала одиночные \, затем остальные спецсимволы -->
        <xsl:variable name="stage03" select="replace($stage02, '\\', '\\\\')"/>
        <xsl:variable name="stage04" select="replace($stage03, '\|', '\\|')"/>
        <xsl:variable name="stage05" select="replace($stage04, '`', '\\`')"/>
        <xsl:variable name="stage06" select="replace($stage05, '\*', '\\*')"/>
        <xsl:variable name="stage07" select="replace($stage06, '_', '\\_')"/>
        <xsl:variable name="stage08" select="replace($stage07, '\[', '\\[')"/>
        <xsl:variable name="stage09" select="replace($stage08, '\]', '\\]')"/>

        <!-- Лишние пробелы схлопываем при отдаче -->
        <xsl:value-of select="normalize-space($stage09)"/>
        
    </xsl:function>
    

    <!-- Преобразование ячейки таблицы в Markdown -->
    
    <xsl:template match="w:tc">
        
        <!-- Текст ячейки -->
        <xsl:value-of select="local:escapeForMarkdown(local:cellText(.))"/>
        
        <!-- Разделитель столбца -->
        <xsl:text>|</xsl:text>
        
    </xsl:template>


    <!-- Преобразование строки таблицы в Markdown -->

    <xsl:template match="w:tr">
        
        <!-- Начало строки таблицы -->
        <xsl:text>|</xsl:text>
        
        <!-- Преобразуем все ячейки строки в Markdown -->
        <xsl:apply-templates select="w:tc"/>
        
        <!-- Перевод строки -->
        <xsl:call-template name="newLine"/>
        
    </xsl:template>


    <!-- Разделитель между заголовком и информативными строками таблицы -->
    
    <xsl:template match="w:tbl" mode="tableHeaderSeparator">
        
        <xsl:text>|</xsl:text>
        
        <xsl:for-each select="w:tr[1]/w:tc">
            <xsl:text>---|</xsl:text>
        </xsl:for-each>
        
        <xsl:text>&#10;</xsl:text>
        
    </xsl:template>
    
    
    <!-- Формирование заголовка таблицы -->
    
    <xsl:template match="w:tbl" mode="tableHeader">
    
        <!-- Преобразуем первую строку таблицы в Markdown -->
        <xsl:apply-templates select="w:tr[1]"/>
        
        <!-- Добавим разделитель -->
        <xsl:apply-templates select="." mode="tableHeaderSeparator"/>        
        
    </xsl:template>
    

    <!-- Преобразование таблицы в Markdown -->
    
    <xsl:template match="w:tbl">
        
        <!-- Заголовок таблицы -->
        <xsl:apply-templates select="." mode="tableHeader"/>
        
         <!-- Преобразуем информативные строки таблицы (все после первой строки) -->
        <xsl:apply-templates select="w:tr[1]/following-sibling::w:tr"/>
        
    </xsl:template>


    <!-- Хватаем документ за его корневой узел -->

    <xsl:template match="/">
        
        <!-- Ищем таблицу стадий и преобразуем ее в Markdown -->
        <xsl:apply-templates select="(//w:tbl[local:isProjectPhasesTable(.)])[1]"/>
        
    </xsl:template>

</xsl:stylesheet>