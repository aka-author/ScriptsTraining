import React from 'react';
import Link from '@docusaurus/Link';
import Layout from '@theme/Layout';

export default function Home() {
  return (
    <Layout
      title="Главная"
      description="Демонстрационный проект Docusaurus с автоматическим блоком совместимости"
    >
      <main className="homePage">
        <section className="hero hero--primary">
          <div className="container">
            <h1 className="hero__title">Документооборот «Архивариус»</h1>
            <p className="hero__subtitle">
              Пример технической документации, где блок «Совместимость» добавляется
              ко всем страницам централизованно через механизм темы Docusaurus.
            </p>
            <Link className="button button--secondary button--lg" to="/docs/intro">
              Открыть документацию
            </Link>
          </div>
        </section>
      </main>
    </Layout>
  );
}
