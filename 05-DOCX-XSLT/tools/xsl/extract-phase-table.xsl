<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
                xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"
                xmlns:xs="http://www.w3.org/2001/XMLSchema"
                xmlns:local="http://local.functions"
                version="2.0"
                exclude-result-prefixes="w xs local">

    <xsl:output method="text" encoding="UTF-8"/>

    <xsl:function name="local:cell-text" as="xs:string">
        <xsl:param name="tc" as="element(w:tc)"/>
        <xsl:sequence select="string-join($tc//w:t, '')"/>
    </xsl:function>

    <xsl:function name="local:md-cell" as="xs:string">
        <xsl:param name="s" as="xs:string"/>
        <xsl:sequence select="replace(normalize-space($s), '\|', '\\|')"/>
    </xsl:function>

    <xsl:template match="/">
        <xsl:variable name="tbl" as="element(w:tbl)"
                      select="(//w:tbl[
                          count(w:tr[1]/w:tc) = 3
                          and local:cell-text(w:tr[1]/w:tc[1]) = 'Стадия'
                          and local:cell-text(w:tr[1]/w:tc[2]) = 'Исполнитель'
                          and local:cell-text(w:tr[1]/w:tc[3]) = 'Заказчик'
                      ])[1]"/>

        <xsl:for-each select="$tbl/w:tr">
            <xsl:text>|</xsl:text>
            <xsl:for-each select="w:tc">
                <xsl:value-of select="local:md-cell(local:cell-text(.))"/>
                <xsl:text>|</xsl:text>
            </xsl:for-each>
            <xsl:text>&#10;</xsl:text>
            <xsl:if test="position() = 1">
                <xsl:text>|</xsl:text>
                <xsl:for-each select="w:tc">
                    <xsl:text>---|</xsl:text>
                </xsl:for-each>
                <xsl:text>&#10;</xsl:text>
            </xsl:if>
        </xsl:for-each>
    </xsl:template>

</xsl:stylesheet>