import fs from "node:fs/promises"
import http from "node:http"
import path from "node:path"
import Verve from "../../src"

themes =
  "editorial-serif":
    mode: "light"
    css: """
      :root, :host {
        --heading-font: "Charter", Georgia, serif;
        --copy-font: "Inter", system-ui, sans-serif;
        --minion-font: "Inter", system-ui, sans-serif;
        --radius-control: 0px;
        --radius-interactive: 0px;
        --radius-surface: 0px;
        --surface-padding: calc(6 * var(--quantum));
        --light-primary-background: oklch(0.98 0.01 85);
        --light-primary-foreground: oklch(0.18 0.02 60);
        --light-primary-highlight: oklch(0.42 0.14 150);
        --light-secondary-background: oklch(0.93 0.02 95);
        --light-tertiary-background: oklch(0.91 0.025 45);
      }
    """
  "dense-saas":
    mode: "light"
    css: """
      :root, :host {
        --heading-font: "Inter", system-ui, sans-serif;
        --copy-font: "Inter", system-ui, sans-serif;
        --minion-font: ui-sans-serif, system-ui, sans-serif;
        --radius-control: 4px;
        --radius-interactive: 4px;
        --radius-surface: 16px;
        --surface-padding: calc(3 * var(--quantum));
        --light-primary-background: oklch(0.99 0.003 245);
        --light-primary-foreground: oklch(0.2 0.015 245);
        --light-primary-highlight: oklch(0.48 0.18 258);
        --light-secondary-background: oklch(0.95 0.008 245);
        --light-tertiary-background: oklch(0.92 0.015 220);
      }
    """
  "warm-consumer-pill":
    mode: "light"
    css: """
      :root, :host {
        --heading-font: ui-rounded, "Quicksand", sans-serif;
        --copy-font: "Seravek", system-ui, sans-serif;
        --minion-font: ui-rounded, system-ui, sans-serif;
        --radius-control: 0.5rem;
        --radius-interactive: calc(infinity * 1px);
        --radius-surface: calc(0.5rem + 1.5rem);
        --surface-padding: calc(6 * var(--quantum));
        --border-width: 1.5px;
        --light-primary-background: oklch(0.98 0.014 60);
        --light-primary-foreground: oklch(0.22 0.03 35);
        --light-primary-highlight: oklch(0.52 0.19 28);
        --light-secondary-background: oklch(0.94 0.02 50);
        --light-tertiary-background: oklch(0.91 0.03 80);
      }
    """
  "neon-dark":
    mode: "dark"
    css: """
      :root, :host {
        --heading-font: "Avenir", "Montserrat", sans-serif;
        --copy-font: system-ui, sans-serif;
        --minion-font: ui-monospace, monospace;
        --radius-control: 2px;
        --radius-interactive: 2px;
        --radius-surface: 14px;
        --dark-primary-background: oklch(0.12 0.02 275);
        --dark-primary-foreground: oklch(0.95 0.01 190);
        --dark-primary-highlight: oklch(0.8 0.19 185);
        --dark-secondary-background: oklch(0.18 0.03 285);
        --dark-tertiary-background: oklch(0.2 0.04 325);
      }
    """

shadowBundleSource = """
  import { component, forms } from "@dashkite/verve";
  import * as Stylist from "@dashkite/stylist";

  class LookbookField extends HTMLElement {
    connectedCallback() {
      if (this.shadowRoot) return;
      const root = this.attachShadow({ mode: "open" });
      Stylist.sheets(root, [ component, forms ]);
      root.innerHTML = `
        <section class="secondary" style="padding: 1rem;">
          <div id="hint" popover="hint">Helpful contextual hint</div>
          <div>
            <label for="shadow-name">Display Name</label>
            <button type="button" popovertarget="hint">?</button>
          </div>
          <input id="shadow-name" type="text" value="Ada Lovelace" />
          <textarea class="short">Notes in prose</textarea>
          <div id="shadow-radio">
            <label><input type="radio" name="choice" checked /> Option A</label>
          </div>
          <div class="error">Validation notice</div>
        </section>
      `;
    }
  }
  customElements.define("lookbook-field", LookbookField);
  window.__lookbookReady = true;
"""

buildLookbookHtml = ( themeName, importMapJson ) ->
  theme = themes[ themeName ]
  """
    <!doctype html>
    <html lang="en" data-mode="#{ theme.mode }">
      <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title>Verve Lookbook - #{ themeName }</title>
        <link rel="stylesheet" href="/application.css">
        <link rel="stylesheet" href="/theme/#{ themeName }.css">
        <script type="importmap">#{ importMapJson }</script>
        <script type="module" src="/shadow.js"></script>
      </head>
      <body>
        <header class="primary">
          <nav aria-label="Main">
            <a href="#prose">Prose</a>
            <a href="#tables">Tables</a>
            <a href="#forms">Forms</a>
          </nav>
        </header>
        <header id="hdr-small" class="small"><span>Small Chrome</span></header>
        <header id="hdr-smaller" class="smaller">
          <span>Smaller Chrome</span>
        </header>
        <main id="prose">
          <hgroup>
            <h1>Verve Lookbook Heading</h1>
            <p>Subtitle inside hgroup</p>
          </hgroup>
          <h2>Section Two</h2>
          <h3>Section Three</h3>
          <h4>Section Four</h4>
          <h5>Section Five</h5>
          <h6>Section Six</h6>
          <p id="body-p">
            Semantic paragraph with <strong>strong</strong>, <em>emphasis</em>,
            <mark>highlighted</mark>, <abbr title="HyperText">HTML</abbr>,
            <del>old</del> <ins>new</ins>, <code>inline()</code>,
            <kbd>Cmd</kbd>, <samp>ok</samp>, and <small>minion small</small>.
          </p>
          <blockquote>Quoted passage in copy context.</blockquote>
          <ul><li>Unordered item</li></ul>
          <ol><li>Ordered item</li></ol>
          <dl><dt>Term</dt><dd>Definition</dd></dl>
          <pre id="pre-block"><code id="pre-code">const x = 1;</code></pre>
          <hr>
          <figure>
            <svg viewBox="0 0 100 20" width="100" height="20">
              <rect width="100" height="20" fill="currentColor"></rect>
            </svg>
            <figcaption>Figure caption in minion context</figcaption>
          </figure>
          <div id="size-smallest" class="smallest">
            <h1>Smallest H1</h1><p>Smallest copy</p>
          </div>
          <div id="size-small" class="small">
            <h1>Small H1</h1>
            <h2>Small H2</h2>
            <h3>Small H3</h3>
            <p>Small copy</p>
          </div>
          <div id="size-large" class="large"><p>Large copy</p></div>
          <div id="size-largest" class="largest">
            <h1>Largest H1</h1><p>Largest copy</p>
          </div>
          <section id="rhythm-probe">
            <p>Intro paragraph before heading.</p>
            <h2 id="rhythm-h2">Rhythm Heading</h2>
            <p id="post-h2-p">Paragraph immediately after heading.</p>
            <p id="inline-strut-p">
              A <sup>1</sup> <sub>2</sub> <code>x</code> <kbd>K</kbd>
            </p>
          </section>
          <section class="secondary" id="tier-secondary">
            <p>Secondary surface section</p>
          </section>
          <section class="tertiary" id="tier-tertiary">
            <p>Tertiary surface section</p>
          </section>
          <section data-mode="dark" id="subtree-dark">
            <p>Forced dark subtree</p>
          </section>
          <article id="card-article">
            <header><strong>Article Card</strong></header>
            <p>Card body</p>
            <footer><small>Card footer</small></footer>
          </article>
          <article id="art-footer-only">
            <p>Footer-only article card</p>
            <footer><small>Footer only</small></footer>
          </article>
          <article id="art-plain">
            <p>Plain article</p>
          </article>
          <article id="art-surface" class="surface">
            <header><strong>Surface Article</strong></header>
            <p>Surface card body</p>
            <footer><small>Surface card footer</small></footer>
          </article>
          <article id="art-nested">
            <p>Outer plain article</p>
            <article>
              <p>Inner</p><footer><small>Nested</small></footer>
            </article>
          </article>
          <aside id="side-aside">
            <h1>Aside H1</h1>
            <h2>Aside H2</h2>
            <h3>Aside H3</h3>
            <p>Aside container</p>
            <lookbook-field id="aside-shadow-field"></lookbook-field>
          </aside>
          <table id="tables">
            <caption>Metrics Table</caption>
            <thead><tr><th>Metric</th><th>Value</th></tr></thead>
            <tbody><tr><td>Quantum</td><td>4px</td></tr></tbody>
            <tfoot><tr><td>Total</td><td>1</td></tr></tfoot>
          </table>
          <details open>
            <summary>Disclosure Details</summary>
            <p>Expanded content</p>
          </details>
          <progress value="70" max="100"></progress>
          <meter value="0.6"></meter>
          <dialog id="modal-dialog"><p>Dialog content</p></dialog>
          <form id="forms">
            <fieldset>
              <legend>Account</legend>
              <input id="plain-input" type="text" value="Hello">
              <textarea id="plain-textarea" class="short">Copy</textarea>
              <select id="plain-select"><option>One</option></select>
              <label><input type="checkbox" checked> Agree</label>
              <div>
                <label><input type="radio" name="r" checked> Radio 1</label>
              </div>
              <div id="range-wrap">
                <input type="range" list="ticks" min="0" max="10">
                <datalist id="ticks">
                  <option value="0" label="0">0</option>
                  <option value="10" label="10">10</option>
                </datalist>
              </div>
              <input type="color" value="#336699">
              <label>Upload<input type="file"></label>
            </fieldset>
            <footer>
              <a id="btn-link" class="button" href="#prose">Link Button</a>
              <button id="btn-disabled" class="button" disabled>
                Disabled
              </button>
              <a role="button" href="#prose">Anchor Button</a>
              <button type="submit">Submit</button>
            </footer>
          </form>
          <section id="parity-probes">
            <div id="parity-default" class="cluster">
              <button id="parity-btn" type="button">Action</button>
              <input id="parity-input" type="text" value="Hello">
              <select id="parity-select"><option>One</option></select>
              <textarea id="parity-textarea" class="shortest">1</textarea>
            </div>
            <div id="border-none-probe" class="cluster"
              style="--border-width: 0px;">
              <button id="bn-btn" type="button">Action</button>
              <input id="bn-input" type="text" value="Hello">
              <select id="bn-select"><option>One</option></select>
              <textarea id="bn-textarea" class="shortest">1</textarea>
            </div>
            <div id="border-thick-probe" class="cluster"
              style="--border-width: 3px;">
              <button id="bt-btn" type="button">Action</button>
              <input id="bt-input" type="text" value="Hello">
              <select id="bt-select"><option>One</option></select>
              <textarea id="bt-textarea" class="shortest">1</textarea>
            </div>
          </section>
          <lookbook-field id="shadow-field"></lookbook-field>
        </main>
        <footer><small>Footer chrome</small></footer>
      </body>
    </html>
  """

buildCascadeHtml = ->
  """
    <!doctype html>
    <html lang="en" data-mode="light">
      <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title>Cascade & Tier Matrix</title>
        <link rel="stylesheet" href="/application.css">
        <style>.unlayered-override { color: rgb(255, 0, 128); }</style>
      </head>
      <body>
        <main>
          <p id="unlayered-p" class="error unlayered-override">Unlayered</p>
          <p id="util-error-p" class="error">Utility Error</p>
          <button id="semantic-btn" class="error" type="button">Btn</button>

          <div id="prim" class="primary">
            <div id="sec-in-prim" class="secondary">
              <div id="ter-in-sec" class="tertiary">T</div>
              <div id="prim-in-sec" class="primary">P</div>
            </div>
          </div>

          <div id="mode-light" data-mode="light">
            <div id="mode-dark-in-light" data-mode="dark">
              <div id="light-in-dark-prim" data-mode="light">LP</div>
              <section id="sec-in-dark" class="secondary">
                <div id="light-in-dark" data-mode="light">LS</div>
              </section>
            </div>
          </div>

          <section class="secondary">
            <div id="dark-in-sec" data-mode="dark">Dark Secondary</div>
          </section>
          <div id="cluster-ref" class="cluster"><span>Ref</span></div>
          <form id="form-ref"><input type="text"></form>

          <div id="grad-probe" class="primary" data-mode="light" style="
            --primary-backdrop-gradient: linear-gradient(
              180deg, rgb(240, 244, 255) 0%, rgb(250, 250, 255) 100%
            );
            --primary-surface-gradient: linear-gradient(
              150deg, rgb(255, 255, 255) 0%, rgb(235, 240, 250) 100%
            );
            --primary-interactive-gradient: linear-gradient(
              150deg, rgb(40, 90, 220) 0%, rgb(25, 65, 190) 100%
            );
            --secondary-surface-gradient: linear-gradient(
              150deg, rgb(230, 245, 245) 0%, rgb(210, 230, 235) 100%
            );
          ">
            <button id="grad-neutral-btn" type="button">Neutral</button>
            <button id="grad-cta-btn" type="submit">Submit</button>
            <article id="grad-card" class="surface">
              <header>Card</header><p>Body</p>
            </article>
            <section class="secondary">
              <button id="grad-sec-btn" type="button">Sec</button>
            </section>
          </div>

          <nav id="aria-nav">
            <a id="nav-plain" href="#prim">Plain</a>
            <a id="nav-current" href="#prim" aria-current="location">Current</a>
            <a id="nav-false" href="#prim" aria-current="false">False</a>
          </nav>

          <div id="polish-probe">
            <article id="surf-parent" class="surface">
              <h3>Nested Surface</h3>
              <pre id="surf-pre"><code>nested()</code></pre>
            </article>
            <article id="surf-borderless" class="surface border-none">
              <p>Borderless contact shadow</p>
            </article>
            <article id="surf-elevated" class="surface elevated">
              <p>Elevated surface</p>
            </article>
            <button id="btn-rest" type="button">Rest</button>
            <button id="btn-forced-hover" type="button"
              data-force-state="hover">Hover</button>
            <button id="btn-cta-rest" class="primary" type="button">
              CTA
            </button>
            <button id="btn-cta-hover" class="primary" type="button"
              data-force-state="hover">CTA Hover</button>
            <button id="btn-icon-lead" type="button">
              <span class="icon">+</span><span>Add</span>
            </button>
            <button id="btn-icon-only" type="button" aria-label="Add">
              <span class="icon">+</span>
            </button>
          </div>

          <probe-shadow id="shadow-root-light"></probe-shadow>
          <section data-mode="dark">
            <probe-shadow id="shadow-in-dark"></probe-shadow>
          </section>
          <section class="secondary">
            <probe-shadow id="shadow-in-sec"></probe-shadow>
          </section>
          <probe-shadow id="shadow-attr-sec" class="secondary"></probe-shadow>
          <probe-shadow id="shadow-attr-dark" data-mode="dark"></probe-shadow>
          <probe-shadow-all id="shadow-all"></probe-shadow-all>
          <probe-shadow-order id="shadow-order"></probe-shadow-order>
          <probe-shadow-compact-a id="shadow-compact-a">
          </probe-shadow-compact-a>
          <probe-shadow-compact-b id="shadow-compact-b">
          </probe-shadow-compact-b>
        </main>
        <script type="module">
          const { sheetMap, all } = await (await fetch("/sheets.json")).json();
          const adopt = (root, list) => {
            root.adoptedStyleSheets = list.map((txt) => {
              const s = new CSSStyleSheet();
              s.replaceSync(txt);
              return s;
            });
          };
          class ProbeShadow extends HTMLElement {
            connectedCallback() {
              if (this.shadowRoot) return;
              const r = this.attachShadow({ mode: "open" });
              adopt(r, [sheetMap.component, sheetMap.forms]);
              r.innerHTML = '<div id="box">Box</div>';
            }
          }
          class ProbeShadowAll extends HTMLElement {
            connectedCallback() {
              if (this.shadowRoot) return;
              const r = this.attachShadow({ mode: "open" });
              adopt(r, all);
              r.innerHTML = '<div id="box" class="error">Err</div>';
            }
          }
          class ProbeShadowOrder extends HTMLElement {
            connectedCallback() {
              if (this.shadowRoot) return;
              const r = this.attachShadow({ mode: "open" });
              adopt(r, [sheetMap.utilities, sheetMap.forms, sheetMap.colors]);
              r.innerHTML = '<button id="err" class="error">Err</button>';
            }
          }
          class ProbeCompactA extends HTMLElement {
            connectedCallback() {
              if (this.shadowRoot) return;
              const r = this.attachShadow({ mode: "open" });
              adopt(r, [sheetMap.component, sheetMap.compact, sheetMap.forms]);
              r.innerHTML = '<form id="f"><input type="text"></form>';
            }
          }
          class ProbeCompactB extends HTMLElement {
            connectedCallback() {
              if (this.shadowRoot) return;
              const r = this.attachShadow({ mode: "open" });
              adopt(r, [sheetMap.component, sheetMap.forms, sheetMap.compact]);
              r.innerHTML = '<form id="f"><input type="text">' +
                '<button id="compact-submit" type="submit">Save</button>' +
                '</form>';
            }
          }
          customElements.define("probe-shadow", ProbeShadow);
          customElements.define("probe-shadow-all", ProbeShadowAll);
          customElements.define("probe-shadow-order", ProbeShadowOrder);
          customElements.define("probe-shadow-compact-a", ProbeCompactA);
          customElements.define("probe-shadow-compact-b", ProbeCompactB);
          window.__cascadeReady = true;
        </script>
      </body>
    </html>
  """

buildStandaloneHtml = ->
  """
    <!doctype html>
    <html lang="en">
      <head>
        <meta charset="utf-8">
        <title>Standalone Shadow DOM</title>
      </head>
      <body>
        <standalone-field id="standalone-host"></standalone-field>
        <standalone-field id="standalone-dark" data-mode="dark">
        </standalone-field>
        <standalone-field id="standalone-light" data-mode="light">
        </standalone-field>
        <script type="module">
          const { sheetMap } = await (await fetch("/sheets.json")).json();
          const adopt = (root, list) => {
            root.adoptedStyleSheets = list.map((txt) => {
              const s = new CSSStyleSheet();
              s.replaceSync(txt);
              return s;
            });
          };
          class StandaloneField extends HTMLElement {
            connectedCallback() {
              if (this.shadowRoot) return;
              const r = this.attachShadow({ mode: "open" });
              adopt(r, [sheetMap.component, sheetMap.forms]);
              r.innerHTML = '<div id="box"><input id="inp" type="text"></div>';
            }
          }
          customElements.define("standalone-field", StandaloneField);
          window.__standaloneReady = true;
        </script>
      </body>
    </html>
  """

buildLayoutHtml = ->
  longUrl = "https://example.com/extremely/long/unbroken/url/segment/" +
    "exceeds/viewport/width/abcdefghijklmnopqrstuvwxyz0123456789/end"
  longCode = "verylongunbrokenidentifiertokenwithoutspaces1234567890abcdef"
  """
    <!doctype html>
    <html lang="en" data-mode="light">
      <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title>Layout Torture</title>
        <link rel="stylesheet" href="/application.css">
      </head>
      <body class="layout header footer">
        <header>
          <nav><a href="#a">Alpha</a><a href="#b">Beta</a></nav>
        </header>
        <main id="main-root">
          <h1>Heading 1</h1>
          <h2>Heading 2</h2>
          <h3>Heading 3</h3>
          <h4>Heading 4</h4>
          <h5>Heading 5</h5>
          <h6>Heading 6</h6>
          <p id="long-url-p">Visit #{ longUrl } right now.</p>
          <p id="viewport-p">Viewport copy</p>
          <div id="narrow-container" class="container"
            style="inline-size: min(100%, 320px);">
            <p id="container-p">Container copy</p>
          </div>
          <p><a id="long-url-a" href="#a">#{ longUrl }</a></p>
          <p><code id="long-code">#{ longCode }</code></p>
          <pre id="pre-block"><code>const x = "#{ longUrl }";</code></pre>

          <div class="grid" id="test-grid">
            <section id="grid-sec"><p>Grid Section</p></section>
            <article id="grid-art">
              <header>Grid Art</header><p>Body</p>
            </article>
            <aside id="grid-aside"><p>Grid Aside</p></aside>
          </div>

          <div class="sidebar" id="test-sidebar">
            <aside id="sb-aside"><p>Sidebar Aside</p></aside>
            <section id="sb-section"><p>Sidebar Main Section</p></section>
          </div>

          <div class="cluster" id="test-cluster">
            <section id="cl-sec-1"><p>Cluster 1</p></section>
            <section id="cl-sec-2"><p>Cluster 2</p></section>
            <aside id="cl-aside"><p>Cluster Aside</p></aside>
          </div>

          <div class="switcher" id="test-switcher">
            <section id="sw-sec-1"><p>Switcher 1</p></section>
            <article id="sw-art-2"><p>Switcher 2</p></article>
          </div>

          <div class="flow" id="test-flow">
            <section id="fl-sec-1"><p>Flow 1</p></section>
            <aside id="fl-aside-2"><p>Flow 2</p></aside>
          </div>

          <div class="layout aside" id="test-layout-aside">
            <section id="la-sec"><p>Layout Aside Sec</p></section>
            <aside id="la-aside"><p>Layout Aside</p></aside>
          </div>

          <table id="narrow-table">
            <thead><tr><th>Key</th><th>Value</th></tr></thead>
            <tbody><tr><td>Quantum</td><td>4px</td></tr></tbody>
          </table>

          <figure id="wide-table-wrap">
            <table id="wide-table">
              <caption>Wide Table</caption>
              <thead>
                <tr>
                  <th>Col1</th><th>Col2</th><th>Col3</th><th>Col4</th>
                  <th>Col5</th><th>Col6</th><th>Col7</th><th>Col8</th>
                </tr>
              </thead>
              <tbody>
                <tr>
                  <td>A1111111</td><td>B2222222</td><td>C3333333</td>
                  <td>D4444444</td><td>E5555555</td><td>F6666666</td>
                  <td>G7777777</td><td>H8888888</td>
                </tr>
              </tbody>
            </table>
          </figure>

          <details open id="det-open">
            <summary>Summary #{ longUrl }</summary>
            <p>Body #{ longUrl }</p>
          </details>

          <dialog open id="dlg-open">
            <p>Dialog #{ longUrl }</p>
          </dialog>
        </main>
        <footer><small>Footer</small></footer>
      </body>
    </html>
  """

buildFormsHtml = ->
  """
    <!doctype html>
    <html lang="en" data-mode="light">
      <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title>Forms & Shadow DOM Probe</title>
        <link rel="stylesheet" href="/application.css">
      </head>
      <body>
        <main>
          <p id="ref-p">Reference copy paragraph</p>
          <form id="light-form">
            <section>
              <div class="field">
                <div id="lh-hint" popover="auto">Light auto hint</div>
                <div>
                  <label for="lh-text">Text</label>
                  <button id="lh-hint-btn" type="button"
                    popovertarget="lh-hint">?</button>
                </div>
                <input id="lh-text" type="text" value="abc">
                <div id="lh-err" class="error">Err</div>
              </div>
              <input id="lh-email" type="email" value="a@b.c">
              <input id="lh-url" type="url" value="https://a.b">
              <input id="lh-pw" type="password" value="secret">
              <input id="lh-num" type="number" value="42">
              <input id="lh-req-cb" type="checkbox" required>
              <input id="lh-unchecked-cb" type="checkbox">
              <input id="lh-req-radio" type="radio" name="rg" required>
              <label><input id="lh-cb" type="checkbox" checked> Check</label>
              <label id="lh-cb-dis-label">
                <input id="lh-cb-dis" type="checkbox" disabled> Disabled Check
              </label>
              <input id="lh-cb-dis-standalone" type="checkbox" disabled>
              <div id="lh-radios">
                <label>
                  <input id="lh-r1" type="radio" name="r1" checked> Radio A
                </label>
                <p id="lh-radio-p">Helper text</p>
                <label>
                  <input id="lh-r2" type="radio" name="r1"> Radio B
                </label>
                <label id="lh-radio-dis-label">
                  <input id="lh-radio-dis" type="radio" name="r1" disabled>
                  Disabled Radio
                </label>
              </div>
              <input id="lh-radio-dis-standalone" type="radio" name="r2"
                disabled>
              <input id="lh-range-dis" type="range" min="0" max="10" disabled>
              <input id="lh-color-dis" type="color" value="#336699" disabled>
              <label id="lh-file-dis-label">
                Upload<input id="lh-file-dis" type="file" disabled>
              </label>
              <input id="lh-file-dis-standalone" type="file" disabled>
              <a id="lh-link-dis" href="#prose" aria-disabled="true">
                Disabled Link
              </a>
              <a id="lh-btn-link-dis" class="button" href="#prose"
                aria-disabled="true">Disabled Button Link</a>
              <a id="lh-role-btn-dis" role="button" href="#prose"
                aria-disabled="true">Disabled Role Button</a>
              <div id="arbor-field-control" class="field-control">
                <label for="afc-inp">Arbor Label</label>
                <input id="afc-inp" type="text" value="ok">
              </div>
              <textarea id="ta-shortest" class="shortest">1</textarea>
              <textarea id="ta-shorter" class="shorter">2</textarea>
              <textarea id="ta-short" class="short">3</textarea>
              <textarea id="ta-default">4</textarea>
              <textarea id="ta-long" class="long">8</textarea>
              <textarea id="ta-longer" class="longer">12</textarea>
              <textarea id="ta-longest" class="longest">16</textarea>
            </section>
            <footer>
              <button type="submit">Submit</button>
            </footer>
          </form>

          <form id="leak-form">
            <label>Field<input type="text" value="x"></label>
          </form>
          <div id="after-form-div"><p id="after-form-p">Sibling</p></div>
          <div class="field" id="field-trailing-radio">
            <div><label for="ftr-r1">Choice</label></div>
            <div id="ftr-radios">
              <label>
                <input id="ftr-r1" type="radio" name="ftr" checked> One
              </label>
            </div>
          </div>

          <vellum-field id="vf-auto"></vellum-field>
          <vellum-field id="vf-hint" mode="hint"></vellum-field>
        </main>
        <section id="wide-form-stage" style="inline-size: 100%; padding: 0;">
          <form id="wide-form">
            <main>
              <vellum-field id="wide-nonprose-field"></vellum-field>
            </main>
            <footer>
              <button id="wide-btn" type="button">Action</button>
            </footer>
          </form>
          <vellum-field id="vf-scaled"
            style="--small-copy-font-size: 19px"></vellum-field>
          <aside id="aside-form-probe">
            <div class="field">
              <div id="aside-lh-hint" popover="auto">Aside auto hint</div>
              <div>
                <label for="aside-lh-text">Aside Text</label>
                <button id="aside-lh-hint-btn" type="button"
                  popovertarget="aside-lh-hint">?</button>
              </div>
              <input id="aside-lh-text" type="text" value="abc">
              <div id="aside-lh-err" class="error">Aside Err</div>
            </div>
            <div id="aside-lh-radios">
              <label>
                <input type="radio" name="ar" checked> Aside Radio
              </label>
              <p id="aside-lh-radio-p">Aside helper text</p>
            </div>
          </aside>
          <compact-form-probe id="compact-probe"></compact-form-probe>
        </section>
        <script type="module">
          const { sheetMap } = await (await fetch("/sheets.json")).json();
          const adopt = (root, list) => {
            root.adoptedStyleSheets = list.map((txt) => {
              const s = new CSSStyleSheet();
              s.replaceSync(txt);
              return s;
            });
          };
          class VellumField extends HTMLElement {
            connectedCallback() {
              if (this.shadowRoot) return;
              const r = this.attachShadow({ mode: "open" });
              adopt(r, [sheetMap.component, sheetMap.forms]);
              const popMode = this.getAttribute("mode") || "auto";
              r.innerHTML = `
                <main class="field">
                  <div id="hint" popover="${popMode}">
                    Contextual field hint text
                  </div>
                  <div>
                    <label for="sf-input">Field Label</label>
                    <button id="hint-btn" type="button"
                      popovertarget="hint">?</button>
                  </div>
                  <input id="sf-input" type="text" value="hello" />
                  <textarea id="sf-ta" class="short">prose</textarea>
                  <div id="sf-radios">
                    <label>
                      <input id="sf-radio" type="radio" name="sr" checked />
                      Opt 1
                    </label>
                  </div>
                  <div id="error" class="error">Validation error message</div>
                </main>
              `;
            }
          }
          class CompactFormProbe extends HTMLElement {
            connectedCallback() {
              if (this.shadowRoot) return;
              const r = this.attachShadow({ mode: "open" });
              adopt(r, [sheetMap.component, sheetMap.forms, sheetMap.compact]);
              r.innerHTML = `
                <form>
                  <footer>
                    <button id="compact-btn" type="button">OK</button>
                  </footer>
                </form>
              `;
            }
          }
          customElements.define("vellum-field", VellumField);
          customElements.define("compact-form-probe", CompactFormProbe);
          window.__formsReady = true;
        </script>
      </body>
    </html>
  """

fetchSafeImportMapJson = ->
  response = await fetch "#{ process.env.ATLAS_URL }/import-map.json"
  raw = await response.text()
  raw.replace /<\/script/gi, "<\\/script"

collectSheetPayload = ->
  sheetMap =
    reset: Verve.reset
    colors: Verve.colors
    color: Verve.color
    typography: Verve.typography
    forms: Verve.forms
    component: Verve.component
    compact: Verve.compact
    animations: Verve.animations
    utilities: Verve.utilities
    application: Verve.application
  for [ k, v ] in ( Object.entries Verve.Lexicon )
    sheetMap[ "Lexicon.#{ k }" ] = v
  for [ k, v ] in ( Object.entries Verve.Semantic )
    sheetMap[ "Semantic.#{ k }" ] = v
  for [ k, v ] in ( Object.entries Verve.Utilities )
    if ( typeof v == "string" ) && !( v.startsWith "https://" )
      sheetMap[ "Utilities.#{ k }" ] = v
  for [ k, v ] in ( Object.entries Verve.Utilities.Types )
    sheetMap[ "Utilities.Types.#{ k }" ] = v
  JSON.stringify { sheetMap, all: Verve.all }

createLookbookServer = ->
  cssPath = path.resolve "build/browser/src/application.css"
  [ appCss, importMapJson ] = await Promise.all [
    fs.readFile cssPath, "utf8"
    fetchSafeImportMapJson()
  ]
  sheetsJson = collectSheetPayload()
  server = http.createServer ( req, res ) ->
    { pathname } = new URL req.url, "http://127.0.0.1"
    if pathname == "/application.css"
      res.writeHead 200, "content-type": "text/css"
      res.end appCss
    else if pathname == "/shadow.js"
      res.writeHead 200, "content-type": "application/javascript"
      res.end shadowBundleSource
    else if pathname == "/sheets.json"
      res.writeHead 200, "content-type": "application/json"
      res.end sheetsJson
    else if pathname.startsWith "/theme/"
      name = pathname.slice 7, -4
      theme = themes[ name ]
      if theme?
        res.writeHead 200, "content-type": "text/css"
        res.end theme.css
      else
        res.writeHead 404
        res.end "Not found"
    else if pathname.startsWith "/page/"
      name = pathname.slice 6
      if themes[ name ]?
        res.writeHead 200, "content-type": "text/html"
        res.end buildLookbookHtml name, importMapJson
      else
        res.writeHead 404
        res.end "Not found"
    else if pathname == "/probe-cascade"
      res.writeHead 200, "content-type": "text/html"
      res.end buildCascadeHtml()
    else if pathname == "/probe-standalone"
      res.writeHead 200, "content-type": "text/html"
      res.end buildStandaloneHtml()
    else if pathname == "/probe-layout"
      res.writeHead 200, "content-type": "text/html"
      res.end buildLayoutHtml()
    else if pathname == "/probe-forms"
      res.writeHead 200, "content-type": "text/html"
      res.end buildFormsHtml()
    else
      res.writeHead 204
      res.end()
    return
  await new Promise ( resolve ) ->
    server.listen 0, "127.0.0.1", resolve
  { port } = server.address()
  { server, baseUrl: "http://127.0.0.1:#{ port }" }

inspectDomSnapshot = ->
  doc = document
  root = doc.documentElement
  getStyle = ( sel ) -> getComputedStyle doc.querySelector sel
  hSizes = ([ 1..6 ].map ( n ) -> parseFloat ( getStyle "h#{ n }" ).fontSize )
  pStyle = getStyle "#body-p"
  smallStyle = getStyle "small"
  codeStyle = getStyle "code"
  preCodeStyle = getStyle "#pre-code"
  inputStyle = getStyle "#plain-input"
  textareaStyle = getStyle "#plain-textarea"
  rootStyle = getComputedStyle root
  bodyBg = ( getComputedStyle doc.body ).backgroundColor
  secBg = ( getStyle "#tier-secondary" ).backgroundColor
  terBg = ( getStyle "#tier-tertiary" ).backgroundColor
  darkBg = ( getStyle "#subtree-dark" ).backgroundColor
  mainRect = ( doc.querySelector "main" ).getBoundingClientRect()
  asideRect = ( doc.querySelector "#side-aside" ).getBoundingClientRect()
  hasBadAutofill = false
  hasGoodAutofill = false
  for sheet in Array.from doc.styleSheets
    try
      for rule in Array.from ( sheet.cssRules ? [])
        txt = rule.cssText ? ""
        if txt.includes "webkit-autofill"
          if txt.includes "var(--background)"
            hasGoodAutofill = true
          if ( txt.includes "rgb(0, 0, 0)" ) || ( txt.includes "#000" )
            hasBadAutofill = true
    catch
      undefined
  shadowHost = doc.querySelector "#shadow-field"
  shadowRoot = shadowHost.shadowRoot
  shadowSection = shadowRoot.querySelector "section.secondary"
  shadowInput = shadowRoot.querySelector "input"
  asideShadowHost = doc.querySelector "#aside-shadow-field"
  asideShadowInput = asideShadowHost.shadowRoot.querySelector "input"
  hintBtn = shadowRoot.querySelector "button[popovertarget='hint']"
  hintBox = shadowRoot.querySelector "#hint"
  errBox = shadowRoot.querySelector ".error"
  hintBtn.click()
  hintOpen = hintBox.matches ":popover-open"
  hintRect = hintBox.getBoundingClientRect()
  hintBox.hidePopover?()
  btnLinkStyle = getStyle "#btn-link"
  btnDisStyle = getStyle "#btn-disabled"
  window.__baseBtnBg = btnLinkStyle.backgroundColor
  smallCopyVar = ( rootStyle.getPropertyValue "--small-copy-font-size" ).trim()
  smallFontVar = ( rootStyle.getPropertyValue "--small-font-size" ).trim()
  measureHeight = ( sel ) ->
    ( doc.querySelector sel ).getBoundingClientRect().height
  inlineStrutStyle = getStyle "#inline-strut-p"
  {
    overflow: root.scrollWidth > window.innerWidth
    scrollWidth: root.scrollWidth
    innerWidth: window.innerWidth
    hSizes
    pFont: pStyle.fontFamily
    pLineHeight: parseFloat pStyle.lineHeight
    pFontSize: parseFloat pStyle.fontSize
    smallFontSize: parseFloat smallStyle.fontSize
    preCodeFontSize: parseFloat preCodeStyle.fontSize
    smallCopyVar: smallCopyVar
    smallFontVar: smallFontVar
    smallestP: parseFloat ( getStyle "#size-smallest p" ).fontSize
    smallP: parseFloat ( getStyle "#size-small p" ).fontSize
    largeP: parseFloat ( getStyle "#size-large p" ).fontSize
    largestP: parseFloat ( getStyle "#size-largest p" ).fontSize
    smallestH1: parseFloat ( getStyle "#size-smallest h1" ).fontSize
    largestH1: parseFloat ( getStyle "#size-largest h1" ).fontSize
    smallH1: parseFloat ( getStyle "#size-small h1" ).fontSize
    smallH2: parseFloat ( getStyle "#size-small h2" ).fontSize
    smallH3: parseFloat ( getStyle "#size-small h3" ).fontSize
    asideH1: parseFloat ( getStyle "#side-aside h1" ).fontSize
    asideH2: parseFloat ( getStyle "#side-aside h2" ).fontSize
    asideH3: parseFloat ( getStyle "#side-aside h3" ).fontSize
    asideP: parseFloat ( getStyle "#side-aside p" ).fontSize
    hdrBase: parseFloat ( getStyle "body > header" ).fontSize
    hdrSmall: parseFloat ( getStyle "#hdr-small" ).fontSize
    hdrSmaller: parseFloat ( getStyle "#hdr-smaller" ).fontSize
    artHeaderBg: ( getStyle "#card-article" ).backgroundColor
    artFooterBg: ( getStyle "#art-footer-only" ).backgroundColor
    artPlainBg: ( getStyle "#art-plain" ).backgroundColor
    artSurfaceBg: ( getStyle "#art-surface" ).backgroundColor
    artNestedBg: ( getStyle "#art-nested" ).backgroundColor
    baseBtnBg: btnLinkStyle.backgroundColor
    disabledOpacity: btnDisStyle.opacity
    disabledCursor: btnDisStyle.cursor
    codeFont: codeStyle.fontFamily
    inputFont: inputStyle.fontFamily
    textareaFont: textareaStyle.fontFamily
    bodyBg
    secBg
    terBg
    darkBg
    mainW: mainRect.width
    asideW: asideRect.width
    hasGoodAutofill
    hasBadAutofill
    shadowSecBg: ( getComputedStyle shadowSection ).backgroundColor
    shadowInputFont: ( getComputedStyle shadowInput ).fontFamily
    shadowInputFs: parseFloat ( getComputedStyle shadowInput ).fontSize
    asideShadowInputFs:
      parseFloat ( getComputedStyle asideShadowInput ).fontSize
    inputRadius: inputStyle.borderRadius
    shadowInputRadius: ( getComputedStyle shadowInput ).borderRadius
    hintOpen
    hintWidth: hintRect.width
    hintHeight: hintRect.height
    hintFontSize: parseFloat ( getComputedStyle hintBox ).fontSize
    errorFontSize: parseFloat ( getComputedStyle errBox ).fontSize
    h2MarginTop: parseFloat ( getStyle "#rhythm-h2" ).marginTop
    postH2MarginTop: parseFloat ( getStyle "#post-h2-p" ).marginTop
    inlineStrutHeight: measureHeight "#inline-strut-p"
    inlineStrutLineHeight: parseFloat inlineStrutStyle.lineHeight
    parity:
      btn: measureHeight "#parity-btn"
      input: measureHeight "#parity-input"
      select: measureHeight "#parity-select"
      ta: measureHeight "#parity-textarea"
    borderNoneParity:
      btn: measureHeight "#bn-btn"
      input: measureHeight "#bn-input"
      select: measureHeight "#bn-select"
      ta: measureHeight "#bn-textarea"
    borderThickParity:
      btn: measureHeight "#bt-btn"
      input: measureHeight "#bt-input"
      select: measureHeight "#bt-select"
      ta: measureHeight "#bt-textarea"
  }

inspectSheetParsing = ->
  appRes = await fetch "/application.css"
  fullCss = await appRes.text()
  sheetsRes = await fetch "/sheets.json"
  { sheetMap } = await sheetsRes.json()
  walkRules = ( rules, out ) ->
    for r in Array.from rules
      if r.style?
        out.push
          selector: r.selectorText
          styleLen: r.style.length
      if r.cssRules?
        walkRules r.cssRules, out
    return
  entries = [
    [ "application.css", fullCss ]
    ( Object.entries sheetMap )...
  ]
  report = {}
  for [ name, txt ] in entries
    s = new CSSStyleSheet()
    error = null
    rulesCount = 0
    topCount = 0
    firstType = null
    emptyRules = []
    try
      s.replaceSync txt
      topCount = s.cssRules.length
      firstType = s.cssRules[ 0 ]?.constructor?.name ? null
      flat = []
      walkRules s.cssRules, flat
      rulesCount = flat.length
      emptyRules =
        ( flat.filter ( r ) -> r.styleLen == 0 ).map ( r ) -> r.selector
    catch e
      error = String e
    report[ name ] = {
      error
      rulesCount
      topCount
      firstType
      txtLen: txt.length
      emptyRules
    }
  report

inspectCascadeMatrix = ->
  doc = document
  gs = ( el ) -> getComputedStyle el
  byId = ( id ) -> doc.getElementById id
  props = ( el ) ->
    s = gs el
    bg: s.backgroundColor
    fg: s.color
    subtle: ( s.getPropertyValue "--surface-subtle" ).trim()
    border: ( s.getPropertyValue "--border-color" ).trim()
    muted: ( s.getPropertyValue "--muted" ).trim()
    focusRing: ( s.getPropertyValue "--focus-ring" ).trim()
  shadowProps = ( id ) ->
    host = byId id
    sr = host.shadowRoot
    host: props host
    box: props ( sr.getElementById "box" )
  cA = byId "shadow-compact-a"
  cB = byId "shadow-compact-b"
  allBox = ( byId "shadow-all" ).shadowRoot.getElementById "box"
  orderErr = ( byId "shadow-order" ).shadowRoot.getElementById "err"
  unlayeredColor: ( gs ( byId "unlayered-p" )).color
  utilErrorColor: ( gs ( byId "util-error-p" )).color
  semanticBtnColor: ( gs ( byId "semantic-btn" )).color
  tiers:
    prim: props ( byId "prim" )
    secInPrim: props ( byId "sec-in-prim" )
    terInSec: props ( byId "ter-in-sec" )
    primInSec: props ( byId "prim-in-sec" )
  modes:
    light: props ( byId "mode-light" )
    darkInLight: props ( byId "mode-dark-in-light" )
    secInDark: props ( byId "sec-in-dark" )
    lightInDark: props ( byId "light-in-dark" )
    lightInDarkPrim: props ( byId "light-in-dark-prim" )
    darkInSec: props ( byId "dark-in-sec" )
  shadows:
    rootLight: shadowProps "shadow-root-light"
    inDark: shadowProps "shadow-in-dark"
    inSec: shadowProps "shadow-in-sec"
    attrSec: shadowProps "shadow-attr-sec"
    attrDark: shadowProps "shadow-attr-dark"
    allBoxColor: ( gs allBox ).color
    orderErrColor: ( gs orderErr ).color
    compactGapA: ( gs ( cA.shadowRoot.getElementById "f" )).gap
    compactGapB: ( gs ( cB.shadowRoot.getElementById "f" )).gap
    compactSubmitBg: ( gs ( cB.shadowRoot.getElementById "compact-submit" ))
      .backgroundColor
    clusterGap: ( gs ( byId "cluster-ref" )).gap
    formGap: ( gs ( byId "form-ref" )).gap
  gradients:
    backdropImg: ( gs ( byId "grad-probe" )).backgroundImage
    backdropRepeat: ( gs ( byId "grad-probe" )).backgroundRepeat
    neutralBg: ( gs ( byId "grad-neutral-btn" )).backgroundColor
    neutralImg: ( gs ( byId "grad-neutral-btn" )).backgroundImage
    ctaBg: ( gs ( byId "grad-cta-btn" )).backgroundColor
    ctaFg: ( gs ( byId "grad-cta-btn" )).color
    ctaImg: ( gs ( byId "grad-cta-btn" )).backgroundImage
    cardImg: ( gs ( byId "grad-card" )).backgroundImage
    secBtnImg: ( gs ( byId "grad-sec-btn" )).backgroundImage
  navAria:
    plainBg: ( gs ( byId "nav-plain" )).backgroundColor
    plainWeight: ( gs ( byId "nav-plain" )).fontWeight
    currentBg: ( gs ( byId "nav-current" )).backgroundColor
    currentWeight: ( gs ( byId "nav-current" )).fontWeight
    falseBg: ( gs ( byId "nav-false" )).backgroundColor
  polish:
    surfBg: ( gs ( byId "surf-parent" )).backgroundColor
    sunkenPreBg: ( gs ( byId "surf-pre" )).backgroundColor
    borderlessShadow: ( gs ( byId "surf-borderless" )).boxShadow
    elevatedShadow: ( gs ( byId "surf-elevated" )).boxShadow
    btnRestBg: ( gs ( byId "btn-rest" )).backgroundColor
    btnForcedHoverBg: ( gs ( byId "btn-forced-hover" )).backgroundColor
    ctaRestBg: ( gs ( byId "btn-cta-rest" )).backgroundColor
    ctaForcedHoverBg: ( gs ( byId "btn-cta-hover" )).backgroundColor
    ctaRestFg: ( gs ( byId "btn-cta-rest" )).color
    ctaForcedHoverFg: ( gs ( byId "btn-cta-hover" )).color
    plainPadStart: parseFloat ( gs ( byId "btn-rest" )).paddingInlineStart
    plainPadEnd: parseFloat ( gs ( byId "btn-rest" )).paddingInlineEnd
    leadPadStart: parseFloat ( gs ( byId "btn-icon-lead" )).paddingInlineStart
    leadPadEnd: parseFloat ( gs ( byId "btn-icon-lead" )).paddingInlineEnd
    iconOnlyW: ( byId "btn-icon-only" ).getBoundingClientRect().width
    iconOnlyH: ( byId "btn-icon-only" ).getBoundingClientRect().height

inspectStandaloneShadow = ->
  host = document.getElementById "standalone-host"
  darkHost = document.getElementById "standalone-dark"
  lightHost = document.getElementById "standalone-light"
  sr = host.shadowRoot
  hs = getComputedStyle host
  inp = sr.getElementById "inp"
  inpStyle = getComputedStyle inp
  fg: hs.color
  bg: hs.backgroundColor
  subtle: ( hs.getPropertyValue "--surface-subtle" ).trim()
  focusRing: ( hs.getPropertyValue "--focus-ring" ).trim()
  inputBg: inpStyle.backgroundColor
  inputRadius: inpStyle.borderRadius
  inputBorderTopWidth: inpStyle.borderTopWidth
  inputPaddingBlock: inpStyle.paddingBlock
  inputFontSize: inpStyle.fontSize
  darkBg: ( getComputedStyle darkHost ).backgroundColor
  lightBg: ( getComputedStyle lightHost ).backgroundColor

inspectLayoutMatrix = ->
  doc = document
  root = doc.documentElement
  ids = [
    "main-root", "grid-sec", "grid-art", "grid-aside"
    "sb-aside", "sb-section", "cl-sec-1", "cl-sec-2", "cl-aside"
    "sw-sec-1", "sw-art-2", "fl-sec-1", "fl-aside-2", "la-sec", "la-aside"
    "narrow-table", "wide-table", "det-open", "dlg-open", "pre-block"
  ]
  rects = {}
  for id in ids
    el = doc.getElementById id
    r = el.getBoundingClientRect()
    s = getComputedStyle el
    rects[ id ] =
      w: r.width
      h: r.height
      top: r.top
      containerType: s.containerType
  narrowTable = doc.getElementById "narrow-table"
  narrowThead = narrowTable.querySelector "thead"
  wideWrap = doc.getElementById "wide-table-wrap"
  headings =
    for n in [ 1..6 ]
      s = getComputedStyle ( doc.querySelector "h#{ n }" )
      fs: parseFloat s.fontSize
      lh: parseFloat s.lineHeight
  innerWidth: window.innerWidth
  scrollWidth: root.scrollWidth
  overflow: root.scrollWidth > window.innerWidth
  narrowContainerEl = doc.getElementById "narrow-container"
  narrowContainerStyle = getComputedStyle narrowContainerEl
  containerPStyle = getComputedStyle ( doc.getElementById "container-p" )
  viewportPStyle = getComputedStyle ( doc.getElementById "viewport-p" )
  narrowTableW: narrowTable.getBoundingClientRect().width
  narrowTheadW: narrowThead.getBoundingClientRect().width
  wideFigureScrollW: wideWrap.scrollWidth
  wideFigureClientW: wideWrap.clientWidth
  narrowContainerType: narrowContainerStyle.containerType
  containerPFs: parseFloat containerPStyle.fontSize
  viewportPFs: parseFloat viewportPStyle.fontSize
  headings: headings
  rects: rects

inspectFormsProbe = ->
  doc = document
  gs = ( el ) -> getComputedStyle el
  byId = ( id ) -> doc.getElementById id
  inputIds = [
    "lh-text", "lh-email", "lh-url"
    "lh-pw", "lh-num", "ta-default"
  ]
  inputFonts =
    for id in inputIds
      id: id
      fontFamily: ( gs ( byId id )).fontFamily
  taIds = [
    "ta-shortest", "ta-shorter", "ta-short"
    "ta-default", "ta-long", "ta-longer", "ta-longest"
  ]
  taHeights =
    for id in taIds
      id: id
      h: ( byId id ).getBoundingClientRect().height
  lhRadio = byId "lh-r1"
  lhCb = byId "lh-cb"
  lhRadioRect = lhRadio.getBoundingClientRect()
  lhCbRect = lhCb.getBoundingClientRect()
  pStyle = gs ( byId "ref-p" )
  afterDiv = byId "after-form-div"
  afterP = byId "after-form-p"
  arborCtrl = byId "arbor-field-control"
  ftrRadios = byId "ftr-radios"
  wideForm = byId "wide-form"
  wideFormMain = doc.querySelector "#wide-form > main"
  wideFormMainStyle = gs wideFormMain
  wideField = byId "wide-nonprose-field"
  wideBtn = byId "wide-btn"
  vfAutoSr = ( byId "vf-auto" ).shadowRoot
  vfMainStyle = gs ( vfAutoSr.querySelector "main.field" )
  vfHintBtn = vfAutoSr.getElementById "hint-btn"
  vfScaledSr = ( byId "vf-scaled" ).shadowRoot
  vfScaledErr = vfScaledSr.getElementById "error"
  vfScaledErrFs = parseFloat ( gs vfScaledErr ).fontSize
  compactBtn = ( byId "compact-probe" ).shadowRoot.getElementById "compact-btn"
  compactBtnStyle = gs compactBtn
  probeShadow = ( id ) ->
    sr = ( byId id ).shadowRoot
    btn = sr.getElementById "hint-btn"
    hint = sr.getElementById "hint"
    inp = sr.getElementById "sf-input"
    ta = sr.getElementById "sf-ta"
    rad = sr.getElementById "sf-radio"
    err = sr.getElementById "error"
    btn.click()
    isOpen: hint.matches ":popover-open"
    hintW: hint.getBoundingClientRect().width
    hintH: hint.getBoundingClientRect().height
    hintFs: parseFloat ( gs hint ).fontSize
    inputFont: ( gs inp ).fontFamily
    taFont: ( gs ta ).fontFamily
    radioAppearance: ( gs rad ).appearance
    radioW: rad.getBoundingClientRect().width
    radioH: rad.getBoundingClientRect().height
    errFs: parseFloat ( gs err ).fontSize
  inputFonts: inputFonts
  taHeights: taHeights
  pFontSize: parseFloat pStyle.fontSize
  afterDivDisplay: ( gs afterDiv ).display
  afterPFontSize: parseFloat ( gs afterP ).fontSize
  arborCtrlDisplay: ( gs arborCtrl ).display
  ftrRadiosFlexDir: ( gs ftrRadios ).flexDirection
  ftrRadiosFontSize: parseFloat ( gs ftrRadios ).fontSize
  lhRadio:
    appearance: ( gs lhRadio ).appearance
    w: lhRadioRect.width
    h: lhRadioRect.height
  lhCb:
    appearance: ( gs lhCb ).appearance
    w: lhCbRect.width
    h: lhCbRect.height
  reqCbBorder: ( gs ( byId "lh-req-cb" )).borderColor
  reqRadioBorder: ( gs ( byId "lh-req-radio" )).borderColor
  accentColor: ( gs ( byId "lh-unchecked-cb" )).borderColor
  wideFormLeft: wideForm.getBoundingClientRect().left
  wideFormMainLeft: wideFormMain.getBoundingClientRect().left
  wideFormMainMarginLeft: wideFormMainStyle.marginLeft
  wideFormMainPaddingLeft: wideFormMainStyle.paddingLeft
  wideSingleColWidth: wideField.getBoundingClientRect().width
  wideBtnWidth: wideBtn.getBoundingClientRect().width
  vfMainPaddingLeft: vfMainStyle.paddingLeft
  vfMainMarginLeft: vfMainStyle.marginLeft
  vfHintBtnWidth: vfHintBtn.getBoundingClientRect().width
  vfScaledErrFs: vfScaledErrFs
  compactBtnWidth: compactBtn.getBoundingClientRect().width
  compactBtnMinInlineSize: compactBtnStyle.minInlineSize
  lhErrFs: parseFloat ( gs ( byId "lh-err" )).fontSize
  lhErrLh: parseFloat ( gs ( byId "lh-err" )).lineHeight
  asideLhErrFs: parseFloat ( gs ( byId "aside-lh-err" )).fontSize
  asideLhErrLh: parseFloat ( gs ( byId "aside-lh-err" )).lineHeight
  lhRadioPFs: parseFloat ( gs ( byId "lh-radio-p" )).fontSize
  lhRadioPLh: parseFloat ( gs ( byId "lh-radio-p" )).lineHeight
  asideLhRadioPFs: parseFloat ( gs ( byId "aside-lh-radio-p" )).fontSize
  asideLhRadioPLh: parseFloat ( gs ( byId "aside-lh-radio-p" )).lineHeight
  lhHintBtnFs: parseFloat ( gs ( byId "lh-hint-btn" )).fontSize
  asideLhHintBtnFs: parseFloat ( gs ( byId "aside-lh-hint-btn" )).fontSize
  disabledControls:
    cbLabel:
      opacity: ( gs ( byId "lh-cb-dis-label" )).opacity
      cursor: ( gs ( byId "lh-cb-dis-label" )).cursor
    cbInner:
      opacity: ( gs ( byId "lh-cb-dis" )).opacity
      cursor: ( gs ( byId "lh-cb-dis" )).cursor
    cbStandalone:
      opacity: ( gs ( byId "lh-cb-dis-standalone" )).opacity
      cursor: ( gs ( byId "lh-cb-dis-standalone" )).cursor
    radioLabel:
      opacity: ( gs ( byId "lh-radio-dis-label" )).opacity
      cursor: ( gs ( byId "lh-radio-dis-label" )).cursor
    radioInner:
      opacity: ( gs ( byId "lh-radio-dis" )).opacity
      cursor: ( gs ( byId "lh-radio-dis" )).cursor
    radioStandalone:
      opacity: ( gs ( byId "lh-radio-dis-standalone" )).opacity
      cursor: ( gs ( byId "lh-radio-dis-standalone" )).cursor
    range:
      opacity: ( gs ( byId "lh-range-dis" )).opacity
      cursor: ( gs ( byId "lh-range-dis" )).cursor
    color:
      opacity: ( gs ( byId "lh-color-dis" )).opacity
      cursor: ( gs ( byId "lh-color-dis" )).cursor
    fileLabel:
      opacity: ( gs ( byId "lh-file-dis-label" )).opacity
      cursor: ( gs ( byId "lh-file-dis-label" )).cursor
    fileStandalone:
      opacity: ( gs ( byId "lh-file-dis-standalone" )).opacity
      cursor: ( gs ( byId "lh-file-dis-standalone" )).cursor
  disabledLinks:
    plain:
      opacity: ( gs ( byId "lh-link-dis" )).opacity
      cursor: ( gs ( byId "lh-link-dis" )).cursor
      pointerEvents: ( gs ( byId "lh-link-dis" )).pointerEvents
    buttonClass:
      opacity: ( gs ( byId "lh-btn-link-dis" )).opacity
      cursor: ( gs ( byId "lh-btn-link-dis" )).cursor
      pointerEvents: ( gs ( byId "lh-btn-link-dis" )).pointerEvents
    roleButton:
      opacity: ( gs ( byId "lh-role-btn-dis" )).opacity
      cursor: ( gs ( byId "lh-role-btn-dis" )).cursor
      pointerEvents: ( gs ( byId "lh-role-btn-dis" )).pointerEvents
  vfAuto: probeShadow "vf-auto"
  vfHint: probeShadow "vf-hint"

export {
  themes
  createLookbookServer
  inspectDomSnapshot
  inspectSheetParsing
  inspectCascadeMatrix
  inspectStandaloneShadow
  inspectLayoutMatrix
  inspectFormsProbe
}
