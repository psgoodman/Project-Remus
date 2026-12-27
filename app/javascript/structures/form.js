// Makes the New Structure form react to its Kind and Status dropdowns.
// The form works without this; this only saves the GM some typing.
// The per-kind rules (default BP, whether a parent is needed) come from
// Structure::KINDS via the form's data-kinds attribute, so nothing is
// hardcoded here.

function setup(form) {
  const kinds = JSON.parse(form.dataset.kinds);

  const kindSelect = form.querySelector('[name="structure[kind]"]');
  const statusSelect = form.querySelector('[name="structure[status]"]');
  const buildTotal = form.querySelector('[name="structure[build_total]"]');
  const resourceCell = form.querySelector('[data-role="resource-field"]');
  const parentCell = form.querySelector('[data-role="parent-field"]');

  // Once the GM types their own build total, stop overwriting it. A value
  // already present on load (a re-rendered form after an error) counts too.
  let buildTotalEdited = buildTotal.value !== "";
  buildTotal.addEventListener("input", () => {
    buildTotalEdited = true;
  });

  // Hidden fields are also disabled so they aren't submitted. Otherwise a
  // leftover deposit choice would be sent along with, say, a shipyard.
  function toggle(cell, visible) {
    cell.style.display = visible ? "" : "none";
    cell.querySelectorAll("input, select").forEach((el) => {
      el.disabled = !visible;
    });
  }

  function update() {
    const rules = kinds[kindSelect.value] || {};

    toggle(resourceCell, kindSelect.value === "deposit");
    toggle(parentCell, rules.needs_parent === true);

    if (!buildTotalEdited) {
      const underConstruction = statusSelect.value === "under_construction";
      buildTotal.value = underConstruction && rules.bp > 0 ? rules.bp : "";
    }
  }

  kindSelect.addEventListener("change", update);
  statusSelect.addEventListener("change", update);
  update();
}

function init() {
  document.querySelectorAll("form[data-structure-form]").forEach(setup);
}

if (document.readyState === "loading") {
  document.addEventListener("DOMContentLoaded", init);
} else {
  init();
}
