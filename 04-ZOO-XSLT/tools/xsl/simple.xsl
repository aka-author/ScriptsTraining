<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema" exclude-result-prefixes="xs" version="2.0">

    <xsl:output method="text"/>

    <xsl:template name="newLine">
        <xsl:text>&#13;&#10;</xsl:text>
    </xsl:template>

    <xsl:template match="animal" mode="asFriend">

        <xsl:text>- </xsl:text>
        <xsl:value-of select="@species"/>
        <xsl:text> </xsl:text>
        <xsl:value-of select="@name"/>
        <xsl:call-template name="newLine"/>

    </xsl:template>

    <!-- Выведем данные о друге животного -->
    <xsl:template match="friend">
        <xsl:apply-templates select="//animal[@id = current()/@ref]" mode="asFriend"/>
    </xsl:template>

    <!-- Выведем карточку животного -->
    <xsl:template match="animal">

        <xsl:text>=========================</xsl:text>
        <xsl:call-template name="newLine"/>
        <xsl:value-of select="@species"/>
        <xsl:text> </xsl:text>
        <xsl:value-of select="@name"/>
        <xsl:call-template name="newLine"/>
        <xsl:value-of select="bio"/>
        <xsl:call-template name="newLine"/>

        <xsl:if test="count(friends/friend) &gt; 0">
            <xsl:text>Друзья:</xsl:text>
            <xsl:call-template name="newLine"/>
            <xsl:apply-templates select="friends/friend"/>
        </xsl:if>

        <xsl:call-template name="newLine"/>

    </xsl:template>
    
    
    
    <xsl:template match="animal" mode="title">
        
        <xsl:text>## </xsl:text>
        <xsl:value-of select="@species"/>
        <xsl:text> </xsl:text>
        <xsl:value-of select="@name"/>
        <xsl:call-template name="newLine"/>
        <xsl:call-template name="newLine"/>
                
    </xsl:template>
    
    
    <xsl:template match="animal" mode="section">
        
        <xsl:apply-templates select="." mode="title"/>
        
        <xsl:value-of select="bio"/>
        <xsl:call-template name="newLine"/>
        <xsl:call-template name="newLine"/>
        
        <xsl:if test="count(friends/friend) &gt; 0">
            <xsl:text>Друзья:</xsl:text>
            <xsl:call-template name="newLine"/>
            <xsl:call-template name="newLine"/>
            <xsl:apply-templates select="friends/friend"/>       
        </xsl:if>
        
        <xsl:call-template name="newLine"/>
        
    </xsl:template>
    
    
    <xsl:template match="zoo" mode="title">
        
        <xsl:text># </xsl:text>
        <xsl:value-of select="@title"/>
        <xsl:call-template name="newLine"/>
        <xsl:call-template name="newLine"/>
        
    </xsl:template>


    <xsl:template match="/">

        <xsl:apply-templates select="zoo" mode="title"/>
        <xsl:apply-templates select="zoo/cage/animal" mode="section"/>
        

    </xsl:template>

</xsl:stylesheet>
