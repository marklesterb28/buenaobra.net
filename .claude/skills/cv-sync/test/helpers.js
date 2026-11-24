// cv-sync page helpers. Paste this whole file into ONE javascript_tool call on the job-site tab,
// then call window.cvs.* in later calls. Re-paste after a page navigation (helpers live in the page).
// Nothing here clicks Save, Post or Send: saving stays a deliberate click.
(() => {
  const norm = (s) => (s || '').replace(/\r\n/g, '\n');

  // Find a text field: a CSS selector, an element, or visible label / aria-label / placeholder text.
  function field(target) {
    if (target instanceof Element) return target;
    try {
      const el = document.querySelector(target);
      if (el) return el;
    } catch (_) { /* not a selector; treat as label text */ }
    const want = String(target).toLowerCase();
    const fields = [...document.querySelectorAll('textarea, input:not([type=hidden]):not([type=checkbox]):not([type=radio]), [contenteditable=true]')]
      .filter((el) => el.offsetParent !== null);
    const labelOf = (el) => [
      el.getAttribute('aria-label'), el.getAttribute('placeholder'), el.name, el.id,
      el.id && document.querySelector(`label[for="${CSS.escape(el.id)}"]`)?.textContent,
      el.closest('label')?.textContent,
      el.getAttribute('aria-labelledby')?.split(' ').map((id) => document.getElementById(id)?.textContent).join(' '),
    ].filter(Boolean).join(' ').toLowerCase();
    return fields.find((el) => labelOf(el).includes(want)) || null;
  }

  // Set a value the way React/Ember/Vue sites accept (native setter + input/change events),
  // then read it back. Typing long text on LinkedIn drops letters; this does not.
  function set(target, value) {
    const el = field(target);
    if (!el) return { ok: false, error: `no visible field matches ${target}` };
    el.focus();
    if (el.isContentEditable) {
      el.textContent = value;
    } else {
      const proto = el instanceof HTMLTextAreaElement ? HTMLTextAreaElement.prototype : HTMLInputElement.prototype;
      Object.getOwnPropertyDescriptor(proto, 'value').set.call(el, value);
    }
    el.dispatchEvent(new InputEvent('input', { bubbles: true, inputType: 'insertFromPaste', data: value }));
    el.dispatchEvent(new Event('change', { bubbles: true }));
    return { ...check(el, value), next: 'Now click into the field and press End, space, Backspace (a real keystroke), then cvs.check again.' };
  }

  // Compare a field's current value with the expected text; report the first difference.
  function check(target, expected) {
    const el = field(target);
    if (!el) return { ok: false, error: `no visible field matches ${target}` };
    const got = norm(el.isContentEditable ? el.innerText : el.value);
    const want = norm(expected);
    if (got === want) return { ok: true, length: got.length };
    let i = 0;
    while (i < got.length && got[i] === want[i]) i++;
    return {
      ok: false, length: got.length, expectedLength: want.length, firstDiffAt: i,
      got: JSON.stringify(got.slice(Math.max(0, i - 20), i + 20)),
      want: JSON.stringify(want.slice(Math.max(0, i - 20), i + 20)),
      trailingSpace: /\s$/.test(got) && !/\s$/.test(want),
    };
  }

  // Pre-flight a text before pasting: length limit, links (Upwork overview rejects them), stray spaces.
  function lint(text, { max, noLinks } = {}) {
    const issues = [];
    if (max && text.length > max) issues.push(`too long: ${text.length} > ${max}`);
    const links = text.match(/\b(?:https?:\/\/|www\.)\S+|\b[a-z0-9-]+\.(?:com|net|io|ph|org|dev)\b/gi) || [];
    if (noLinks && links.length) issues.push(`links not allowed here: ${links.join(', ')}`);
    if (/ \n| $|  /.test(text)) issues.push('double or trailing spaces');
    return { ok: issues.length === 0, length: text.length, issues };
  }

  // LinkedIn: report every "Notify network" switch and whether it is on. Must be off before Save.
  function notifyNetwork() {
    const hits = [...document.querySelectorAll('input[type=checkbox], [role=switch]')].filter((el) => {
      const box = el.closest('div, label, fieldset');
      return /notify network/i.test((box?.textContent || '') + (el.getAttribute('aria-label') || ''));
    });
    return hits.map((el) => ({ on: el.checked ?? el.getAttribute('aria-checked') === 'true', label: el.getAttribute('aria-label') }));
  }

  // List visible text fields with their labels, to pick a target for set/check.
  function fields() {
    return [...document.querySelectorAll('textarea, input:not([type=hidden]):not([type=checkbox]):not([type=radio]), [contenteditable=true]')]
      .filter((el) => el.offsetParent !== null)
      .map((el, i) => ({
        i, tag: el.tagName.toLowerCase(), type: el.type, id: el.id || undefined, name: el.name || undefined,
        label: (el.getAttribute('aria-label') || el.getAttribute('placeholder')
          || (el.id && document.querySelector(`label[for="${CSS.escape(el.id)}"]`)?.textContent) || '').trim().slice(0, 60),
        length: (el.value ?? el.innerText ?? '').length,
      }));
  }

  window.cvs = { field, set, check, lint, notifyNetwork, fields };
  return 'cvs ready: cvs.fields(), cvs.lint(text,{max,noLinks}), cvs.set(target,text), cvs.check(target,text), cvs.notifyNetwork()';
})();
