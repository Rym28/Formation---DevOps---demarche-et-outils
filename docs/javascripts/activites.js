// Page « Activités » : les réponses restent dans le navigateur (localStorage), et un bouton les copie pour le chat.
(function () {
  var PREFIX = "mg708-activite:";

  function fields() { return document.querySelectorAll("[data-act]"); }

  function label(el) {
    var row = el.closest("tr");
    var first = row ? row.querySelector("td").textContent.trim() : "";
    var head = el.closest("table").querySelectorAll("th")[el.closest("td").cellIndex];
    return { row: first, col: head ? head.textContent.trim() : "" };
  }

  function texte(scope) {
    var noms = { f1: "Flash 1 (DevOps ou pas ?)", f2: "Flash 2 (thermomètre CALMS)", f3: "Flash 3 (indicateurs DORA)", f4: "Flash 4 (postes de l'usine)", f5: "Flash 5 (qui gère quoi ?)", a1: "Activité 1 (chaîne de valeur)", a2: "Activité 2 (collaboration)", a3: "Activité 3 (feuille de route)" };
    var parts = {}, ordre = [];
    fields().forEach(function (el) {
      var id = el.dataset.act, m = id.split("-")[0];
      if (scope && m !== scope) return;
      var v = (el.value || "").trim();
      if (!v) return;
      var l = label(el), cle = m + "|" + l.row;
      if (!parts[cle]) { parts[cle] = []; ordre.push(cle); }
      parts[cle].push(l.col + " : " + v);
    });
    var out = [], courant = "";
    ordre.forEach(function (cle) {
      var m = cle.split("|")[0];
      if (m !== courant) { out.push("== " + noms[m] + " =="); courant = m; }
      out.push(cle.split("|")[1] + " → " + parts[cle].join(" ; "));
    });
    return out.join("\n");
  }

  function message(btn, txt) {
    var msg = btn.parentNode.querySelector(".act-msg");
    if (!msg) return;
    msg.textContent = txt;
    setTimeout(function () { msg.textContent = ""; }, 4000);
  }

  function copier(txt, btn) {
    if (!txt) { message(btn, "Rien à copier : remplissez d'abord les cases."); return; }
    function secours() {
      var t = document.createElement("textarea");
      t.value = txt; document.body.appendChild(t); t.select();
      try { document.execCommand("copy"); message(btn, "Copié : collez dans le chat."); }
      catch (e) { message(btn, "Copie impossible : sélectionnez le texte à la main."); }
      document.body.removeChild(t);
    }
    if (navigator.clipboard && window.isSecureContext) {
      navigator.clipboard.writeText(txt).then(function () { message(btn, "Copié : collez dans le chat."); }, secours);
    } else { secours(); }
  }

  // « Vérifier » : chaque réponse est comparée à data-bon ; les cases vides ne sont pas comptées fausses
  function verifier(btn) {
    var juste = 0, vide = 0, els = document.querySelectorAll('[data-act^="' + btn.dataset.scope + '-"][data-bon]');
    els.forEach(function (el) {
      effacerMarque(el);
      if (!el.value) { vide++; return; }
      var ok = el.value === el.dataset.bon;
      if (ok) juste++;
      el.classList.add(ok ? "act-ok" : "act-ko");
      el.setAttribute("aria-invalid", ok ? "false" : "true");
    });
    btn.parentNode.querySelector(".act-msg").textContent = juste + " bonne" + (juste > 1 ? "s" : "") + " réponse" + (juste > 1 ? "s" : "") + " sur " + els.length +
      (vide ? " (" + vide + " sans réponse)" : "") + ".";
  }

  function effacerMarque(el) { el.classList.remove("act-ok", "act-ko"); el.removeAttribute("aria-invalid"); }

  // « Calculer mon bilan » : total sur 20 et lettre(s) la ou les plus faibles
  function bilan(btn) {
    var total = 0, min = 5, faibles = [], vide = 0, els = document.querySelectorAll('select[data-act^="' + btn.dataset.scope + '-"]');
    els.forEach(function (el) {
      if (!el.value) { vide++; return; }
      var n = parseInt(el.value, 10), nom = el.closest("tr").querySelector("strong").textContent;
      total += n;
      if (n < min) { min = n; faibles = [nom]; } else if (n === min) faibles.push(nom);
    });
    btn.parentNode.querySelector(".act-msg").textContent = vide ? "Notez d'abord les cinq lignes." :
      "Total : " + total + " sur 20. " + (faibles.length === els.length ? "Toutes les lettres sont au même niveau." : "À renforcer d'abord : " + faibles.join(", ") + ".");
  }

  function init() {
    var els = fields();
    if (!els.length) return;
    els.forEach(function (el) {
      if (el.dataset.ready) return;
      el.dataset.ready = "1";
      var v = null;
      try { v = localStorage.getItem(PREFIX + el.dataset.act); } catch (e) {}
      if (v !== null) el.value = v;
      var save = function () { try { localStorage.setItem(PREFIX + el.dataset.act, el.value); } catch (e) {} };
      el.addEventListener("input", save);
      el.addEventListener("change", function () { effacerMarque(el); });
      el.addEventListener("change", save);
    });
    document.querySelectorAll(".act-copy").forEach(function (btn) {
      if (btn.dataset.ready) return;
      btn.dataset.ready = "1";
      btn.addEventListener("click", function () { copier(texte(btn.dataset.scope), btn); });
    });
    [[".act-check", verifier], [".act-bilan", bilan]].forEach(function (c) {
      document.querySelectorAll(c[0]).forEach(function (btn) {
        if (btn.dataset.ready) return;
        btn.dataset.ready = "1";
        btn.addEventListener("click", function () { c[1](btn); });
      });
    });
    document.querySelectorAll(".act-clear").forEach(function (btn) {
      if (btn.dataset.ready) return;
      btn.dataset.ready = "1";
      btn.addEventListener("click", function () {
        if (!confirm("Effacer toutes vos réponses de cette page ?")) return;
        fields().forEach(function (el) {
          el.value = "";
          try { localStorage.removeItem(PREFIX + el.dataset.act); } catch (e) {}
        });
        message(btn, "Réponses effacées.");
      });
    });
  }

  if (window.document$ && window.document$.subscribe) window.document$.subscribe(init);
  else document.addEventListener("DOMContentLoaded", init);
})();
