<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:local="http://documentat.io"
    exclude-result-prefixes="xs" version="2.0">

    <xsl:output method="text"/>


    <!-- 
        Запросы к модели
    -->


    <!-- Принадлежит ли элемент группе? -->

    <xsl:function name="local:isInGroup" as="xs:boolean">

        <xsl:param name="item" as="element()"/>
        <xsl:param name="groupName" as="xs:string"/>

        <xsl:variable name="root" select="root($item)"/>

        <xsl:sequence select="
                exists(
                $root//element[@xsi:type = 'archimate:CompositionRelationship']
                [
                @target = $item/@id
                and
                @source =
                $root//element[@xsi:type = 'archimate:Grouping']
                [@name = $groupName]
                /@id
                ]
                )
                "/>

    </xsl:function>


    <!-- 
        Элементы Markdown
    -->

    <!-- Перевод строки -->

    <xsl:template name="mdLFCR">
        <xsl:text>&#10;&#13;</xsl:text>
    </xsl:template>

    <!-- Заголовок раздела -->

    <xsl:template name="sectionHeading">

        <xsl:param name="headingLevel" select="'##'"/>
        <xsl:param name="headingText"/>

        <xsl:text>&#10;&#13;</xsl:text>
        <xsl:value-of select="$headingLevel"/>
        <xsl:text> </xsl:text>
        <xsl:value-of select="$headingText"/>

    </xsl:template>


    <!-- Заголовок раздела, описывающего предмет -->

    <xsl:template match="*" mode="mdHeading">

        <xsl:param name="headingLevel" select="'###'"/>

        <xsl:text>&#10;&#13;&#10;&#13;</xsl:text>
        <xsl:value-of select="$headingLevel"/>
        <xsl:text> </xsl:text>
        <xsl:value-of select="@name"/>

    </xsl:template>


    <!-- Схема предмета -->

    <xsl:template match="*" mode="mdDiagram">

        <xsl:value-of select="concat('![', @name, ']')"/>
        <xsl:value-of select="concat('(', @name, '.svg)')"/>

    </xsl:template>


    <!-- Описание предмета -->

    <xsl:template match="*" mode="mdSubjectDescription">

        <xsl:if test="documentation">

            <xsl:call-template name="mdLFCR"/>
            <xsl:call-template name="mdLFCR"/>

            <xsl:value-of select="documentation"/>

        </xsl:if>

    </xsl:template>


    <!-- 
        Бизнес-процессы
    -->

    <xsl:template match="*[@xsi:type = 'archimate:BusinessProcess']" mode="mdSubjectDetails">

        <xsl:variable name="wsdPath" select="concat('../../src/processes/', @name, '.wsd')"/>

        <xsl:if test="unparsed-text-available($wsdPath)">

            <xsl:text>&#10;&#13;&#10;&#13;</xsl:text>

            <xsl:value-of select="concat('![', @name, ']')"/>
            <xsl:value-of select="concat('(', @name, '.svg)')"/>

        </xsl:if>

    </xsl:template>


    <!-- 
        Автоматизированные системы
    -->

    <xsl:template match="*[@xsi:type = 'archimate:ApplicationComponent']"
        mode="mdSubjectDescription">

        <xsl:variable name="descrPath" select="concat('../../src/systems/', @name, '.md')"/>

        <xsl:if test="unparsed-text-available($descrPath)">
            <xsl:variable name="md" select="unparsed-text($descrPath)"/>
            <xsl:value-of select="replace($md, '^[\r\n]*#+[^\r\n]*', '')"/>
        </xsl:if>

    </xsl:template>


    <xsl:template match="*[@xsi:type = 'archimate:ApplicationComponent']" mode="mdSubjectDetails">
        <!-- Поддерживаемые бизнес-процессы -->
        <!-- Смежные автоматизированные системы -->
    </xsl:template>


    <!-- 
        Произвольные предметы 
    -->

    <xsl:template match="*" mode="mdSubjectSection">

        <xsl:apply-templates select="." mode="mdHeading"/>

        <xsl:apply-templates select="." mode="mdSubjectDescription"/>

        <xsl:apply-templates select="." mode="mdSubjectDetails"/>

    </xsl:template>



    <!-- 
        Документ как таковой 
    -->

    <xsl:template match="*" mode="mdDocumentHeading">

        <xsl:text>---&#10;</xsl:text>
        <xsl:text>title: "</xsl:text>
        <xsl:value-of select="@name"/>
        <xsl:text>"&#10;</xsl:text>
        <xsl:text>subtitle: "Описание корпоративной архитектуры"&#10;</xsl:text>
        <xsl:text>---&#10;&#10;</xsl:text>

    </xsl:template>


    <xsl:template match="/">

        <!-- Заголовок документа -->

        <xsl:apply-templates select="*" mode="mdDocumentHeading"/>


        <!-- Разделы по бизнес-процессам -->

        <xsl:call-template name="sectionHeading">
            <xsl:with-param name="headingText" select="'Бизнес-процессы'"/>
        </xsl:call-template>

        <xsl:apply-templates select="//*[@xsi:type = 'archimate:BusinessProcess']"
            mode="mdSubjectSection"/>

        <!-- Разделы по внутренним автоматизированным системам -->

        <xsl:call-template name="sectionHeading">
            <xsl:with-param name="headingText" select="'Автоматизированные системы'"/>
        </xsl:call-template>

        <xsl:apply-templates
            select="//*[@xsi:type = 'archimate:ApplicationComponent' and local:isInGroup(., 'EasyKYC')]"
            mode="mdSubjectSection"/>

    </xsl:template>

</xsl:stylesheet>
