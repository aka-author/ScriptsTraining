<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform" xmlns:loc="http://documentat.io"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xpath-default-namespace="http://docbook.org/ns/docbook" exclude-result-prefixes="#all"
    version="2.0">

    <xsl:output method="html" indent="yes"/>


    <!-- 
        Utilities
    -->

    <xsl:template name="CRLF">
        <xsl:text>&#13;&#10;</xsl:text>
    </xsl:template>


    <xsl:function name="loc:documentFolderUri" as="xs:anyURI">

        <xsl:param name="context" as="node()"/>

        <xsl:variable name="documentUri" select="document-uri(root($context))"/>
        <xsl:variable name="parts" select="tokenize($documentUri, '/')"/>
        <xsl:variable name="folderUri" select="string-join($parts[position() &lt; last()], '/')"/>

        <xsl:value-of select="$folderUri"/>

    </xsl:function>


    <xsl:function name="loc:relatedFileUri" as="xs:anyURI">

        <xsl:param name="context" as="node()"/>
        <xsl:param name="relativeUriOrPath" as="xs:string"/>

        <xsl:variable name="folder" select="loc:documentFolderUri($context)"/>

        <xsl:variable name="relative" select="replace($relativeUriOrPath, '\\', '/')"/>

        <xsl:value-of select="concat($folder, '/', $relative)"/>

    </xsl:function>


    <xsl:function name="loc:replaceFileType">

        <xsl:param name="uriOrPath"/>

        <xsl:param name="newFileType"/>

        <xsl:variable name="fileType" select="concat('.', replace($newFileType, '^\.', ''))"/>

        <xsl:sequence select="replace($uriOrPath, '\.[^./\\]+$', $fileType)"/>

    </xsl:function>


    <xsl:function name="loc:hasFileType" as="xs:boolean">

        <xsl:param name="fileref"/>

        <xsl:param name="fileTypes"/>

        <xsl:variable name="fileType" select="tokenize($fileref, '\.')[last()]"/>

        <xsl:variable name="types"
            select="tokenize(normalize-space(replace(replace($fileTypes, '\.', ' '), '[,;\s]+', ' ')), ' ')"/>

        <xsl:sequence select="$fileType = $types"/>

    </xsl:function>


    <!-- 
        Detecting element levels 
    -->

    <xsl:template match="section/title" mode="level">
        <xsl:value-of select="count(ancestor::section) - 1"/>
    </xsl:template>


    <xsl:template match="*" mode="level">
        <xsl:value-of select="1"/>
    </xsl:template>


    <xsl:function name="loc:level" as="xs:integer">

        <xsl:param name="element"/>

        <xsl:apply-templates select="$element" mode="level"/>

    </xsl:function>


    <!-- 
        Detecting tables, table titles and table-involved paragraphs
    -->

    <!-- Detecting tables -->

    <xsl:template match="*" mode="isTable" as="xs:boolean">
        <xsl:sequence select="false()"/>
    </xsl:template>


    <xsl:template match="informaltable" mode="isTable" as="xs:boolean">
        <xsl:sequence select="true()"/>
    </xsl:template>


    <xsl:template match="table" mode="isTable" as="xs:boolean">
        <xsl:sequence select="true()"/>
    </xsl:template>


    <xsl:function name="loc:isTable" as="xs:boolean">

        <xsl:param name="suspect"/>

        <xsl:choose>
            <xsl:when test="empty($suspect)">
                <xsl:sequence select="false()"/>
            </xsl:when>
            <xsl:otherwise>
                <xsl:apply-templates select="$suspect" mode="isTable"/>
            </xsl:otherwise>
        </xsl:choose>

    </xsl:function>


    <!-- Detecting table titles -->

    <xsl:template match="*" mode="isTableTitle" as="xs:boolean">
        <xsl:sequence select="false()"/>
    </xsl:template>


    <xsl:template
        match="para[loc:isTable(following-sibling::*[1]) and starts-with(normalize-space(.), 'Таблица.')]"
        mode="isTableTitle" as="xs:boolean">
        <xsl:sequence select="true()"/>
    </xsl:template>


    <xsl:function name="loc:isTableTitle" as="xs:boolean">

        <xsl:param name="suspect"/>

        <xsl:apply-templates select="$suspect" mode="isTableTitle"/>

    </xsl:function>


    <!-- Detecting regular paragraphs before tables -->

    <xsl:template match="*" mode="isRegularParaBeforeTable" as="xs:boolean">
        <xsl:sequence select="false()"/>
    </xsl:template>


    <xsl:template match="para[loc:isTable(following-sibling::*[1]) and not(loc:isTableTitle(.))]"
        mode="isRegularParaBeforeTable" as="xs:boolean">
        <xsl:sequence select="true()"/>
    </xsl:template>


    <xsl:function name="loc:isRegularParaBeforeTable" as="xs:boolean">

        <xsl:param name="suspect"/>

        <xsl:apply-templates select="$suspect" mode="isRegularParaBeforeTable"/>

    </xsl:function>


    <!-- Detecting regular paragraphs after tables -->

    <xsl:template match="*" mode="isRegularParaAfterTable" as="xs:boolean">
        <xsl:sequence select="false()"/>
    </xsl:template>


    <xsl:template match="para[loc:isTable(preceding-sibling::*[1]) and not(loc:isTableTitle(.))]"
        mode="isRegularParaAfterTable" as="xs:boolean">
        <xsl:sequence select="true()"/>
    </xsl:template>


    <xsl:function name="loc:isRegularParaAfterTable" as="xs:boolean">

        <xsl:param name="suspect"/>

        <xsl:apply-templates select="$suspect" mode="isRegularParaAfterTable"/>

    </xsl:function>


    <!-- 
        Detecting wide objects
    -->

    <xsl:template match="*" mode="isWide" as="xs:boolean">
        <xsl:sequence select="false()"/>
    </xsl:template>


    <xsl:function name="loc:isWide" as="xs:boolean">

        <xsl:param name="suspect"/>

        <xsl:apply-templates select="$suspect" mode="isWide"/>

    </xsl:function>


    <!-- 
        Deteching Frontmatter sections 
    -->

    <xsl:template match="*" mode="isFrontmatterTitle" as="xs:boolean">
        <xsl:sequence select="false()"/>
    </xsl:template>


    <xsl:template match="section/title[upper-case(.) = 'ЛИСТ СОГЛАСОВАНИЯ']"
        mode="isFrontmatterTitle" as="xs:boolean">
        <xsl:sequence select="true()"/>
    </xsl:template>


    <xsl:template match="section/title[upper-case(.) = 'ЛИСТ РЕГИСТРАЦИИ ИЗМЕНЕНИЙ']"
        mode="isFrontmatterTitle" as="xs:boolean">
        <xsl:sequence select="true()"/>
    </xsl:template>


    <xsl:template match="section/title[upper-case(.) = 'АННОТАЦИЯ']" mode="isFrontmatterTitle"
        as="xs:boolean">
        <xsl:sequence select="true()"/>
    </xsl:template>


    <xsl:function name="loc:isFrontmatterTitle" as="xs:boolean">

        <xsl:param name="suspect"/>

        <xsl:apply-templates select="$suspect" mode="isFrontmatterTitle"/>

    </xsl:function>


    <xsl:function name="loc:isFrontmatterSect" as="xs:boolean">

        <xsl:param name="suspect"/>

        <xsl:sequence select="loc:isFrontmatterTitle($suspect/title)"/>
    </xsl:function>


    <!-- 
        Detecting main part sections
    -->

    <xsl:function name="loc:isMainPartSect" as="xs:boolean">

        <xsl:param name="suspect"/>

        <xsl:sequence select="not(loc:isFrontmatterSect($suspect))"/>

    </xsl:function>


    <!-- 
        Detecting intro sections 
    -->

    <xsl:template match="*" mode="isIntroTitle" as="xs:boolean">
        <xsl:sequence select="false()"/>
    </xsl:template>


    <xsl:template match="section/title[upper-case(.) = 'ТЕРМИНЫ И ОПРЕДЕЛЕНИЯ']" mode="isIntroTitle"
        as="xs:boolean">
        <xsl:sequence select="true()"/>
    </xsl:template>


    <xsl:template match="section/title[upper-case(.) = 'ОБОЗНАЧЕНИЯ И СОКРАЩЕНИЯ']"
        mode="isIntroTitle" as="xs:boolean">
        <xsl:sequence select="true()"/>
    </xsl:template>


    <xsl:function name="loc:isIntroTitle" as="xs:boolean">

        <xsl:param name="suspect"/>

        <xsl:apply-templates select="$suspect" mode="isIntroTitle"/>

    </xsl:function>


    <xsl:function name="loc:isIntroSect" as="xs:boolean">

        <xsl:param name="suspect"/>

        <xsl:sequence select="loc:isIntroTitle($suspect/title)"/>

    </xsl:function>


    <!-- 
        Detecting appendices
    -->

    <!-- Detecting appendix titles -->

    <xsl:template match="*" mode="isAppendixTitle" as="xs:boolean">
        <xsl:sequence select="false()"/>
    </xsl:template>


    <xsl:template match="section/title[starts-with(upper-case(.), 'ПРИЛОЖЕНИЕ')]"
        mode="isAppendixTitle" as="xs:boolean">
        <xsl:sequence select="true()"/>
    </xsl:template>


    <xsl:function name="loc:isAppendixTitle" as="xs:boolean">

        <xsl:param name="suspect"/>

        <xsl:apply-templates select="$suspect" mode="isAppendixTitle"/>

    </xsl:function>


    <!-- Detecting appendices -->

    <xsl:template match="*" mode="isAppendix" as="xs:boolean">
        <xsl:sequence select="false()"/>
    </xsl:template>


    <xsl:template match="section[loc:isAppendixTitle(title)]" mode="isAppendix" as="xs:boolean">
        <xsl:sequence select="true()"/>
    </xsl:template>


    <xsl:function name="loc:isAppendix" as="xs:boolean">

        <xsl:param name="suspect"/>

        <xsl:apply-templates select="$suspect" mode="isAppendix"/>

    </xsl:function>


    <!-- Detecting appendix subsections -->

    <xsl:template match="*" mode="isAppendixSubsect" as="xs:boolean">
        <xsl:sequence select="false()"/>
    </xsl:template>


    <xsl:template match="section[ancestor::section[loc:isAppendix(.)]]" mode="isAppendixSubsect"
        as="xs:boolean">
        <xsl:sequence select="true()"/>
    </xsl:template>


    <xsl:function name="loc:isAppendixSubsect" as="xs:boolean">

        <xsl:param name="suspect"/>

        <xsl:apply-templates select="$suspect" mode="isAppendixSubsect"/>

    </xsl:function>


    <!-- Detecting elements nested in an appendix -->

    <xsl:template match="*" mode="isInAppendix" as="xs:boolean">
        <xsl:sequence select="false()"/>
    </xsl:template>


    <xsl:template match="*[ancestor::section[loc:isAppendix(.)]]" mode="isInAppendix"
        as="xs:boolean">
        <xsl:sequence select="true()"/>
    </xsl:template>


    <xsl:function name="loc:isInAppendix" as="xs:boolean">

        <xsl:param name="suspect"/>

        <xsl:apply-templates select="$suspect" mode="isInAppendix"/>

    </xsl:function>


    <!-- 
        Detecting regular sections
    -->

    <xsl:function name="loc:isRegularSect" as="xs:boolean">

        <xsl:param name="suspect"/>

        <xsl:sequence
            select="not(loc:isFrontmatterSect($suspect) or loc:isIntroSect($suspect) or loc:isAppendix($suspect) or loc:isAppendixSubsect($suspect))"/>

    </xsl:function>


    <!-- 
        Detecting output style names 
    -->

    <xsl:template match="*" mode="styleName"/>


    <xsl:template match="*" mode="hasStyleName" as="xs:boolean">

        <xsl:variable name="styleName">
            <xsl:apply-templates select="." mode="styleName"/>
        </xsl:variable>

        <xsl:sequence select="$styleName != ''"/>

    </xsl:template>


    <xsl:function name="loc:hasStyleName" as="xs:boolean">

        <xsl:param name="element"/>

        <xsl:apply-templates select="$element" mode="hasStyleName"/>

    </xsl:function>


    <!-- 
        Assembling anchor pairs 
    -->

    <xsl:template name="anchorPaitOpen">

        <xsl:param name="anchorLabel"/>

        <xsl:param name="anchorName"/>

        <a name="{$anchorName}">
            <xsl:value-of select="$anchorLabel"/>
        </a>

    </xsl:template>


    <xsl:template name="anchorPaitClose">

        <xsl:param name="anchorLabel"/>

        <xsl:param name="anchorName"/>

        <a name="{concat('_', $anchorName)}">
            <xsl:value-of select="$anchorLabel"/>
        </a>

    </xsl:template>


    <xsl:template name="unlinkedAnchor">

        <xsl:param name="anchorLabel"/>

        <xsl:param name="anchorName"/>

        <xsl:variable name="seed">
            <zoo/>
        </xsl:variable>

        <xsl:variable name="uniqueAnchorName"
            select="concat($anchorName, '_', generate-id($seed/*))"/>

        <xsl:call-template name="anchorPaitOpen">
            <xsl:with-param name="anchorName" select="$uniqueAnchorName"/>
            <xsl:with-param name="anchorLabel" select="$anchorLabel"/>
        </xsl:call-template>

    </xsl:template>


    <xsl:template name="anchorPair">

        <xsl:param name="anchorContent"/>

        <xsl:param name="anchorLabel"/>

        <xsl:param name="anchorName"/>

        <xsl:call-template name="anchorPaitOpen">
            <xsl:with-param name="anchorName" select="$anchorName"/>
            <xsl:with-param name="anchorLabel" select="$anchorLabel"/>
        </xsl:call-template>

        <xsl:copy-of select="$anchorContent"/>

        <xsl:call-template name="anchorPaitClose">
            <xsl:with-param name="anchorName" select="$anchorName"/>
            <xsl:with-param name="anchorLabel" select="$anchorLabel"/>
        </xsl:call-template>

    </xsl:template>


    <xsl:function name="loc:styleAnchorName">

        <xsl:param name="element"/>

        <xsl:param name="styleName"/>

        <xsl:value-of select="concat('style_', generate-id($element))"/>

    </xsl:function>


    <xsl:template match="*" mode="styleAnchorPair">

        <xsl:param name="anchorContent"/>

        <xsl:param name="styleName"/>

        <xsl:choose>

            <xsl:when test="loc:hasStyleName(.)">

                <xsl:call-template name="anchorPair">

                    <xsl:with-param name="anchorContent">
                        <xsl:copy-of select="$anchorContent"/>
                    </xsl:with-param>

                    <xsl:with-param name="anchorLabel">
                        <xsl:value-of select="$styleName"/>
                    </xsl:with-param>

                    <xsl:with-param name="anchorName" select="concat('style_', generate-id(.))"/>

                </xsl:call-template>

            </xsl:when>

            <xsl:otherwise>
                <xsl:copy-of select="$anchorContent"/>
            </xsl:otherwise>

        </xsl:choose>

    </xsl:template>


    <!-- 
        Assembling fields
    -->

    <xsl:template name="wordField">

        <xsl:param name="fieldCode"/>

        <xsl:variable name="tmp">
            <foo/>
        </xsl:variable>

        <a name="{concat('field_', generate-id($tmp/*))}">
            <xsl:value-of select="$fieldCode"/>
        </a>

    </xsl:template>


    <!-- 
        Defining the page orientation
    -->

    <xsl:template name="pageLandscape">

        <xsl:call-template name="unlinkedAnchor">
            <xsl:with-param name="anchorName" select="'orientation'"/>
            <xsl:with-param name="anchorLabel" select="'landscape'"/>            
        </xsl:call-template>

    </xsl:template>


    <xsl:template name="pagePortrait">
        
        <xsl:call-template name="unlinkedAnchor">
            <xsl:with-param name="anchorName" select="'orientation'"/>
            <xsl:with-param name="anchorLabel" select="'portrait'"/>            
        </xsl:call-template>
        
    </xsl:template>
    

    <!-- 
        Assembling output elements
    -->

    <!-- Inline nodes -->

    <xsl:template match="node()[name() = '']">
        <xsl:copy-of select="."/>
    </xsl:template>


    <xsl:template match="emphasis">

        <b>
            <xsl:apply-templates/>
        </b>

    </xsl:template>


    <xsl:template match="literal">
        
        <tt>
            <xsl:apply-templates/>
        </tt>
        
    </xsl:template>
    

    <!-- Any paragraph -->

    <xsl:template match="para" mode="styleName">
        <xsl:text>Абзац основной</xsl:text>
    </xsl:template>


    <xsl:template
        match="para[loc:isRegularParaBeforeTable(.) and not(loc:isRegularParaAfterTable(.))]"
        mode="styleName">
        <xsl:text>Абзац перед таблицей</xsl:text>
    </xsl:template>


    <xsl:template
        match="para[not(loc:isRegularParaBeforeTable(.)) and loc:isRegularParaAfterTable(.)]"
        mode="styleName">
        <xsl:text>Абзац после таблицы</xsl:text>
    </xsl:template>


    <xsl:template match="para[loc:isRegularParaBeforeTable(.) and loc:isRegularParaAfterTable(.)]"
        mode="styleName">
        <xsl:text>Абзац между таблицами</xsl:text>
    </xsl:template>


    <xsl:template match="para">

        <xsl:apply-templates select="." mode="styleAnchorPair">

            <xsl:with-param name="anchorContent">
                <p>
                    <xsl:apply-templates/>
                </p>
            </xsl:with-param>

            <xsl:with-param name="styleName">
                <xsl:apply-templates select="." mode="styleName"/>
            </xsl:with-param>

        </xsl:apply-templates>

    </xsl:template>


    <!-- Lists and list items -->

    <xsl:template match="listitem/para">

        <xsl:apply-templates/>

    </xsl:template>


    <xsl:template match="listitem">

        <li>
            <xsl:apply-templates/>
        </li>

    </xsl:template>


    <xsl:template match="itemizedlist" mode="styleName">
        <xsl:text>Список марк 1</xsl:text>
    </xsl:template>


    <xsl:template match="itemizedlist">

        <xsl:apply-templates select="." mode="styleAnchorPair">

            <xsl:with-param name="anchorContent">
                <ul>
                    <xsl:apply-templates/>
                </ul>
            </xsl:with-param>

            <xsl:with-param name="styleName">
                <xsl:apply-templates select="." mode="styleName"/>
            </xsl:with-param>

        </xsl:apply-templates>

    </xsl:template>


    <xsl:template match="orderedlist" mode="styleName">
        <xsl:text>Список нум 1</xsl:text>
    </xsl:template>


    <xsl:template match="orderedlist">

        <xsl:apply-templates select="." mode="styleAnchorPair">

            <xsl:with-param name="anchorContent">
                <ol>
                    <xsl:apply-templates/>
                </ol>
            </xsl:with-param>

            <xsl:with-param name="styleName">
                <xsl:apply-templates select="." mode="styleName"/>
            </xsl:with-param>

        </xsl:apply-templates>

    </xsl:template>


    <!-- Figures and images -->

    <xsl:template match="imagedata" mode="styleName">
        <xsl:text>Рисунок изображение</xsl:text>
    </xsl:template>


    <xsl:template match="imagedata[loc:hasFileType(@fileref, 'puml,gv')]" mode="imgFileType">

        <xsl:value-of select="'svg'"/>

    </xsl:template>


    <xsl:template match="imagedata" mode="imgFileType"/>


    <xsl:function name="loc:imgFileType">

        <xsl:param name="imagedata"/>

        <xsl:apply-templates select="$imagedata" mode="imgFileType"/>

    </xsl:function>


    <xsl:template match="imagedata" mode="relativeImgFileUri">

        <xsl:value-of select="loc:replaceFileType(@fileref, loc:imgFileType(.))"/>

    </xsl:template>


    <xsl:template match="imagedata">

        <xsl:variable name="relativeImgFileUri">
            <xsl:apply-templates select="." mode="relativeImgFileUri"/>
        </xsl:variable>

        <xsl:apply-templates select="." mode="styleAnchorPair">

            <xsl:with-param name="anchorContent">
                <img src="{loc:relatedFileUri(., $relativeImgFileUri)}"/>
            </xsl:with-param>

            <xsl:with-param name="styleName">
                <xsl:apply-templates select="." mode="styleName"/>
            </xsl:with-param>

        </xsl:apply-templates>

    </xsl:template>


    <xsl:template match="figure/title" mode="styleName">
        <xsl:text>Рисунок подпись</xsl:text>
    </xsl:template>


    <xsl:template match="figure/title">

        <xsl:apply-templates select="." mode="styleAnchorPair">

            <xsl:with-param name="anchorContent">
                <p>
                    <xsl:text>Рисунок </xsl:text>
                    <xsl:call-template name="wordField">
                        <xsl:with-param name="fieldCode">STYLEREF "Heading 1" \n</xsl:with-param>
                    </xsl:call-template>
                    <xsl:text>.</xsl:text>
                    <xsl:call-template name="wordField">
                        <xsl:with-param name="fieldCode">SEQ Рисунок \s 1 \* ARABIC</xsl:with-param>
                    </xsl:call-template>
                    <xsl:text>. </xsl:text>
                    <xsl:value-of select="."/>
                </p>                                 
            </xsl:with-param>

            <xsl:with-param name="styleName">
                <xsl:apply-templates select="." mode="styleName"/>
            </xsl:with-param>

        </xsl:apply-templates>

    </xsl:template>


    <xsl:template match="figure">

        <xsl:apply-templates select=".//imagedata"/>

        <xsl:apply-templates select="title"/>

    </xsl:template>


    <!-- Tables -->

    <xsl:template match="para[loc:isTableTitle(.)]" mode="styleName">
        <xsl:text>Таблица заголовок</xsl:text>
    </xsl:template>


    <xsl:template match="*" mode="sectNumberFieldCode">
        <xsl:text>STYLEREF "Heading 1" \n</xsl:text>
    </xsl:template>


    <xsl:template match="para[loc:isInAppendix(.)]" mode="sectNumberFieldCode">
        <xsl:text>STYLEREF "Заголовок 1 Прил" \n \t</xsl:text>
    </xsl:template>


    <xsl:template match="*" mode="objNumberFieldCode">
        <xsl:text>SEQ Таблица \s 1 \* ARABIC</xsl:text>
    </xsl:template>


    <xsl:template match="para[loc:isInAppendix(.)]" mode="objNumberFieldCode">
        <xsl:text>SEQ Таблица</xsl:text>
        <xsl:value-of select="generate-id(ancestor::*[loc:isAppendix(.)])"/>
        <xsl:text> \s 1 \* ARABIC</xsl:text>
    </xsl:template>


    <xsl:template match="para[loc:isTableTitle(.)]" mode="isWide" as="xs:boolean">
        <xsl:sequence select="loc:isWide(following-sibling::*[1])"/>        
    </xsl:template>
    

    <xsl:template match="para[loc:isTableTitle(.)]">
        
        <xsl:if test="loc:isWide(.)">
            <xsl:call-template name="pageLandscape"/>            
        </xsl:if>

        <xsl:apply-templates select="." mode="styleAnchorPair">

            <xsl:with-param name="anchorContent">
                <p>
                    <xsl:text>Таблица </xsl:text>
                    <xsl:call-template name="wordField">
                        <xsl:with-param name="fieldCode">
                            <xsl:apply-templates select="." mode="sectNumberFieldCode"/>
                        </xsl:with-param>
                    </xsl:call-template>
                    <xsl:text>.</xsl:text>
                    <xsl:call-template name="wordField">
                        <xsl:with-param name="fieldCode">
                            <xsl:apply-templates select="." mode="objNumberFieldCode"/>
                        </xsl:with-param>
                    </xsl:call-template>
                    <xsl:value-of select="substring-after(., 'Таблица')"/>
                </p>
            </xsl:with-param>

            <xsl:with-param name="styleName">
                <xsl:apply-templates select="." mode="styleName"/>
            </xsl:with-param>

        </xsl:apply-templates>

    </xsl:template>


    <xsl:template match="*[loc:isTable(.)]" mode="isWide" as="xs:boolean">
        <xsl:sequence select="count(tgroup[1]/tbody/row[1]/*) &gt; 6"/>
    </xsl:template>


    <xsl:template match="*[not(loc:isWide(.))]/tgroup/thead/row/entry" mode="styleName">
        <xsl:text>Таблица заголовок столбца</xsl:text>
    </xsl:template>
    
    
    <xsl:template match="*[loc:isWide(.)]/tgroup/thead/row/entry" mode="styleName">
        <xsl:text>Таблица заголовок столбца мелкий</xsl:text>
    </xsl:template>


    <xsl:template match="thead/row/entry">

        <th>
            <xsl:apply-templates select="." mode="styleAnchorPair">

                <xsl:with-param name="anchorContent">
                    <xsl:apply-templates/>
                </xsl:with-param>

                <xsl:with-param name="styleName">
                    <xsl:apply-templates select="." mode="styleName"/>
                </xsl:with-param>

            </xsl:apply-templates>
        </th>

    </xsl:template>


    <xsl:template match="*[not(loc:isWide(.))]/tgroup/tbody/row/entry" mode="styleName">
        <xsl:text>Таблица основной</xsl:text>
    </xsl:template>


    <xsl:template match="*[loc:isWide(.)]/tgroup/tbody/row/entry" mode="styleName">
        <xsl:text>Таблица основной мелкий</xsl:text>
    </xsl:template>
    

    <xsl:template match="tbody/row/entry">

        <td>
            <xsl:apply-templates select="." mode="styleAnchorPair">

                <xsl:with-param name="anchorContent">
                    <xsl:apply-templates/>
                </xsl:with-param>

                <xsl:with-param name="styleName">
                    <xsl:apply-templates select="." mode="styleName"/>
                </xsl:with-param>

            </xsl:apply-templates>
        </td>

    </xsl:template>


    <xsl:template match="row">

        <tr>
            <xsl:apply-templates/>
        </tr>

    </xsl:template>


    <xsl:template match="colspec"/>


    <xsl:template match="tgroup | thead | tbody">

        <xsl:apply-templates/>

    </xsl:template>


    <xsl:template match="informaltable | table" mode="styleName">
        <xsl:text>Таблица основная</xsl:text>
    </xsl:template>


    <xsl:template match="informaltable | table">

        <xsl:apply-templates select="." mode="styleAnchorPair">

            <xsl:with-param name="anchorContent">
                <table>
                    <xsl:apply-templates/>
                </table>
            </xsl:with-param>

            <xsl:with-param name="styleName">
                <xsl:apply-templates select="." mode="styleName"/>
            </xsl:with-param>

        </xsl:apply-templates>
        
        <xsl:if test="loc:isWide(.)">
            <xsl:call-template name="pagePortrait"/>            
        </xsl:if>
        
    </xsl:template>


    <!-- Sections -->

    <xsl:template match="section[loc:isFrontmatterSect(.)]/title" mode="styleName">
        <xsl:text>Заголовок служебного раздела</xsl:text>
    </xsl:template>


    <xsl:template match="section[loc:isIntroSect(.)]/title" mode="styleName">
        <xsl:text>Заголовок 1 без номера</xsl:text>
    </xsl:template>


    <xsl:template match="section[loc:isRegularSect(.)]/title" mode="styleName">
        <xsl:value-of select="concat('Heading ', loc:level(.))"/>
    </xsl:template>


    <xsl:template match="section[loc:isAppendix(.)]/title" mode="styleName">
        <xsl:text>Заголовок 1 Прил</xsl:text>
    </xsl:template>


    <xsl:template match="section[loc:isAppendixSubsect(.)]/title" mode="styleName">
        <xsl:value-of select="concat('Заголовок ', loc:level(.), ' Прил')"/>
    </xsl:template>


    <xsl:template match="*" mode="sectTitleContent">

        <xsl:apply-templates/>

    </xsl:template>


    <xsl:template match="section[loc:isAppendix(.)]/title" mode="sectTitleContent">

        <xsl:text>&#8201;</xsl:text>

    </xsl:template>


    <xsl:template match="section/title">

        <xsl:apply-templates select="." mode="styleAnchorPair">

            <xsl:with-param name="anchorContent">
                <xsl:element name="{concat('h', loc:level(.))}">
                    <xsl:apply-templates select="." mode="sectTitleContent"/>
                </xsl:element>
            </xsl:with-param>

            <xsl:with-param name="styleName">
                <xsl:apply-templates select="." mode="styleName"/>
            </xsl:with-param>

        </xsl:apply-templates>

    </xsl:template>


    <xsl:template match="section/section">

        <xsl:apply-templates/>

    </xsl:template>


    <xsl:template match="article/section">

        <xsl:call-template name="anchorPair">

            <xsl:with-param name="anchorContent">
                <xsl:apply-templates select="section[loc:isFrontmatterSect(.)]"/>
            </xsl:with-param>

            <xsl:with-param name="anchorLabel" select="'frontmatter'"/>

            <xsl:with-param name="anchorName" select="'part_1'"/>

        </xsl:call-template>

        <xsl:call-template name="anchorPair">

            <xsl:with-param name="anchorContent">
                <xsl:apply-templates select="section[loc:isMainPartSect(.)]"/>
            </xsl:with-param>

            <xsl:with-param name="anchorLabel" select="'main'"/>

            <xsl:with-param name="anchorName" select="'part_2'"/>

        </xsl:call-template>

    </xsl:template>


    <xsl:template match="info"/>


    <xsl:template name="metaProps">

        <xsl:variable name="metaUri" select="
                resolve-uri(
                replace(tokenize(base-uri(/), '/')[last()], '\.xml$', '-meta.xml'),
                base-uri(/))"/>

        <xsl:variable name="meta" select="document($metaUri)"/>

        <xsl:for-each select="$meta//*[@name]">

            <xsl:call-template name="CRLF"/>

            <xsl:call-template name="anchorPair">

                <xsl:with-param name="anchorContent">
                    <xsl:value-of select="."/>
                </xsl:with-param>

                <xsl:with-param name="anchorLabel" select="@name"/>

                <xsl:with-param name="anchorName" select="concat('part_', generate-id(.))"/>

            </xsl:call-template>

        </xsl:for-each>

    </xsl:template>


    <xsl:template match="article">

        <html>
            <head>
                <title>
                    <xsl:value-of select="section/title"/>
                </title>
            </head>
            <body>
                <xsl:call-template name="metaProps"/>
                <xsl:apply-templates/>
            </body>
        </html>

    </xsl:template>


    <xsl:template match="*">

        <xsl:copy>

            <xsl:copy-of select="@*"/>

            <xsl:apply-templates/>

        </xsl:copy>

    </xsl:template>


    <!--
        Creating an output HTML
    -->

    <xsl:template name="doctypeHtml5">
        <xsl:text disable-output-escaping="yes"><![CDATA[<!DOCTYPE html>]]></xsl:text>
    </xsl:template>


    <xsl:template match="/">

        <xsl:call-template name="doctypeHtml5"/>
        <xsl:call-template name="CRLF"/>

        <xsl:apply-templates/>

    </xsl:template>

</xsl:stylesheet>
