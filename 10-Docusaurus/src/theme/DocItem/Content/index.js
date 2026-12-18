import React from 'react';
import OriginalContent from '@theme-original/DocItem/Content';
import {useDoc} from '@docusaurus/plugin-content-docs/client';

const COMPATIBILITY_BY_DOC_ID = {
  intro: ['1.0', '1.1', '2.0'],
  installation: ['1.1', '1.2', '2.0'],
  configuration: ['1.2', '2.0'],
  users: ['1.0', '1.1', '1.2', '2.0'],
  roles: ['1.1', '2.0'],
  import: ['1.2', '2.0', '2.1'],
  export: ['2.0', '2.1'],
  reports: ['1.1', '1.2', '2.0', '2.1'],
  audit: ['2.0', '2.1'],
  troubleshooting: ['1.0', '1.1', '1.2', '2.0', '2.1'],
};

function CompatibilityBlock({versions}) {
  return (
    <section className="compatibilityBlock" aria-labelledby="compatibility-title">
      <h2 id="compatibility-title" className="compatibilityBlock__title">
        Совместимость
      </h2>
      <ul className="compatibilityBlock__list">
        {versions.map((version) => (
          <li key={version} className="compatibilityBlock__badge">
            версия {version}
          </li>
        ))}
      </ul>
    </section>
  );
}

export default function ContentWrapper(props) {
  const {metadata} = useDoc();
  const versions = COMPATIBILITY_BY_DOC_ID[metadata.id] ?? ['не указана'];

  return (
    <>
      <CompatibilityBlock versions={versions} />
      <OriginalContent {...props} />
    </>
  );
}
