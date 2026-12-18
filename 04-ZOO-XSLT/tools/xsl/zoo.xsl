<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform" version="2.0">


    <xsl:output method="text"/>
    
    <xsl:template match="animal">
        <xsl:value-of select="@species"/>
        <xsl:text> </xsl:text>
        <xsl:value-of select="@name"/>
        <xsl:text>&#13;&#10;</xsl:text>
    </xsl:template>
    
    <xsl:template match="animal" mode="addressBook">
        <xsl:value-of select="@species"/>
        <xsl:text> </xsl:text>
        <xsl:value-of select="@name"/>
        <xsl:text> </xsl:text>
        <xsl:text>клетка № </xsl:text>
        <xsl:value-of select="parent::cage/@id"/>
        <xsl:text>&#13;&#10;</xsl:text>
    </xsl:template>
    
    <xsl:template match="zoo" mode="addressBook">
        <xsl:text>=======================&#13;&#10;</xsl:text>
        <xsl:value-of select="@title"/>
        <xsl:text>&#13;&#10;Адресная книга&#13;&#10;</xsl:text>
        <!--
        <xsl:apply-templates select="descendant::animal" mode="addressBook"/>
        -->
        
        <xsl:for-each-group select="descendant::animal"
            group-by="upper-case(substring(@name, 1, 1))">
            
            <xsl:sort select="current-grouping-key()"/>
            
            <xsl:text>&#13;&#10;</xsl:text>
            <xsl:value-of select="current-grouping-key()"/>
            <xsl:text>&#13;&#10;</xsl:text>
            
            <xsl:apply-templates select="current-group()" mode="addressBook">
                <xsl:sort select="@name"/>
            </xsl:apply-templates>
            
        </xsl:for-each-group>
        
    </xsl:template>
    
    
    <xsl:template match="cage">
        <xsl:text>Клетка: </xsl:text>
        <xsl:value-of select="@habitat"/>
        <xsl:text>&#13;&#10;</xsl:text>
        <xsl:apply-templates/>
    </xsl:template>
    
    <xsl:template match="zoo">
        <xsl:text>=======================&#13;&#10;</xsl:text>
        <xsl:value-of select="@title"/>
        <xsl:text>&#13;&#10;=======================&#13;&#10;</xsl:text>
        <!-- <xsl:apply-templates/> -->
        
        <xsl:for-each-group select="descendant::animal"
            group-by="upper-case(substring(@name, 1, 1))">
            
            <xsl:sort select="current-grouping-key()"/>
            
            <xsl:text>&#13;&#10;</xsl:text>
            <xsl:value-of select="current-grouping-key()"/>
            <xsl:text>&#13;&#10;</xsl:text>
            
            <xsl:apply-templates select="current-group()" mode="addressBook">
                <xsl:sort select="@name"/>
            </xsl:apply-templates>
            
        </xsl:for-each-group>
        
        
    </xsl:template>
    
    <xsl:template match="/">        
        <!-- <xsl:apply-templates/> -->
        
        <xsl:apply-templates select="zoo" mode="addressBook"/>
        
    </xsl:template>
    
</xsl:stylesheet>
