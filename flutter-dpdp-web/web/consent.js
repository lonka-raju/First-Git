(function () {
  var script = document.currentScript;
  if (!script) {
    var scripts = document.getElementsByTagName("script");
    script = scripts[scripts.length - 1];
  }
  var business = script.getAttribute("data-business") || "business";
  var noticeVersion = parseInt(script.getAttribute("data-notice") || "1", 10);
  var purposes = (script.getAttribute("data-purposes") || "")
    .split("|")
    .map(function (p) { return p.trim(); })
    .filter(Boolean);
  var langs = (script.getAttribute("data-lang") || "en,hi").split(",");
  var noticeUrl = script.getAttribute("data-notice-url") || "#";
  var requestUrl = script.getAttribute("data-request-url") || "#";
  var withdrawUrl = script.getAttribute("data-withdraw-url") || "#";

  try {
    var cfgRaw = localStorage.getItem("dpdp_config_" + business);
    if (cfgRaw) {
      var cfg = JSON.parse(cfgRaw);
      if (cfg.purposes && cfg.purposes.length) purposes = cfg.purposes;
      if (cfg.noticeVersion) noticeVersion = cfg.noticeVersion;
      if (cfg.noticeUrl) noticeUrl = cfg.noticeUrl;
      if (cfg.requestUrl) requestUrl = cfg.requestUrl;
      if (cfg.withdrawUrl) withdrawUrl = cfg.withdrawUrl;
    }
  } catch (e) {}

  localStorage.setItem("dpdp_detected_" + business, new Date().toISOString());

  var copy = {
    en: {
      title: "We use personal data only with your permission",
      body: "Choose the purposes you allow. You can change this later.",
      accept: "Accept all",
      reject: "Reject",
      choose: "Save choices",
      notice: "Privacy notice",
      withdraw: "Withdraw consent",
      manage: "Manage consent",
    },
    hi: {
      title: "हम व्यक्तिगत डेटा केवल आपकी अनुमति से उपयोग करते हैं",
      body: "जिन कामों की अनुमति देनी है, उन्हें चुनें। बाद में बदल सकते हैं।",
      accept: "सभी स्वीकार करें",
      reject: "अस्वीकार करें",
      choose: "पसंद सहेजें",
      notice: "गोपनीयता सूचना",
      withdraw: "सहमति वापस लें",
      manage: "सहमति बदलें",
    },
  };

  var lang = langs.indexOf("en") >= 0 ? "en" : langs[0] || "en";
  var choiceKey = "dpdp_choice_" + business;

  function uid() {
    return "cns-js-" + Date.now() + "-" + Math.floor(Math.random() * 10000);
  }

  function pushEvent(action, chosen) {
    var events = [];
    try {
      events = JSON.parse(localStorage.getItem("dpdp_events_" + business) || "[]");
    } catch (e) {}
    events.push({
      id: uid(),
      person: "Website visitor",
      contact: "",
      at: new Date().toISOString(),
      purposes: chosen,
      action: action,
      noticeVersion: noticeVersion,
    });
    localStorage.setItem("dpdp_events_" + business, JSON.stringify(events));
    localStorage.setItem(
      choiceKey,
      JSON.stringify({ action: action, purposes: chosen, at: new Date().toISOString() })
    );
  }

  function el(tag, attrs, children) {
    var node = document.createElement(tag);
    Object.keys(attrs || {}).forEach(function (k) {
      if (k === "style") node.setAttribute("style", attrs[k]);
      else if (k.slice(0, 2) === "on") node.addEventListener(k.slice(2).toLowerCase(), attrs[k]);
      else node.setAttribute(k, attrs[k]);
    });
    (children || []).forEach(function (c) {
      node.appendChild(typeof c === "string" ? document.createTextNode(c) : c);
    });
    return node;
  }

  var root = el("div", {
    id: "dpdp-consent-root",
    style:
      "position:fixed;left:16px;right:16px;bottom:16px;z-index:2147483000;font-family:system-ui,sans-serif;",
  });

  function render(forceOpen) {
    root.innerHTML = "";
    var existing = null;
    try {
      existing = JSON.parse(localStorage.getItem(choiceKey) || "null");
    } catch (e) {}
    var t = copy[lang] || copy.en;
    var box = el("div", {
      style:
        "max-width:720px;margin:0 auto;background:#fff;border:1px solid #ddd6cc;border-radius:14px;box-shadow:0 10px 30px rgba(0,0,0,.12);padding:16px 18px;color:#1c2426;",
    });

    if (existing && !forceOpen) {
      box.appendChild(
        el("div", { style: "display:flex;gap:12px;align-items:center;justify-content:space-between;flex-wrap:wrap;" }, [
          el("div", {}, [
            el("strong", {}, [t.manage]),
            el("div", { style: "font-size:13px;color:#5c676a;margin-top:4px;" }, [
              existing.action + (existing.purposes && existing.purposes.length ? " · " + existing.purposes.join(", ") : ""),
            ]),
          ]),
          el("div", { style: "display:flex;gap:8px;flex-wrap:wrap;" }, [
            button(t.manage, function () { render(true); }, false),
            button(t.withdraw, function () {
              pushEvent("withdraw", existing.purposes || []);
              render(false);
            }, true),
          ]),
        ])
      );
      root.appendChild(box);
      return;
    }

    var checks = [];
    box.appendChild(el("div", { style: "display:flex;justify-content:space-between;gap:8px;align-items:center;" }, [
      el("strong", { style: "font-size:16px;" }, [t.title]),
      langs.indexOf("hi") >= 0 && langs.indexOf("en") >= 0
        ? button(lang === "en" ? "हिन्दी" : "English", function () {
            lang = lang === "en" ? "hi" : "en";
            render(true);
          }, false)
        : el("span", {}, []),
    ]));
    box.appendChild(el("p", { style: "margin:8px 0 10px;color:#5c676a;font-size:14px;" }, [t.body]));
    purposes.forEach(function (p) {
      var id = "dpdp-p-" + p;
      var input = el("input", { type: "checkbox", id: id });
      input.checked = true;
      checks.push({ purpose: p, input: input });
      box.appendChild(
        el("label", { style: "display:flex;gap:8px;align-items:center;margin:6px 0;font-size:14px;" }, [
          input,
          p,
        ])
      );
    });
    var links = el("div", { style: "margin:10px 0;font-size:13px;" }, [
      el("a", { href: noticeUrl, target: "_blank", style: "color:#0f5c6b;margin-right:12px;" }, [t.notice]),
      el("a", { href: requestUrl, target: "_blank", style: "color:#0f5c6b;" }, ["Delete or correct data"]),
    ]);
    box.appendChild(links);
    box.appendChild(
      el("div", { style: "display:flex;gap:8px;flex-wrap:wrap;" }, [
        button(t.accept, function () {
          pushEvent("accept", purposes.slice());
          render(false);
        }, true),
        button(t.reject, function () {
          pushEvent("reject", []);
          render(false);
        }, false),
        button(t.choose, function () {
          var chosen = checks.filter(function (c) { return c.input.checked; }).map(function (c) { return c.purpose; });
          pushEvent(chosen.length === purposes.length ? "accept" : chosen.length ? "choose" : "reject", chosen);
          render(false);
        }, false),
      ])
    );
    root.appendChild(box);
  }

  function button(label, onClick, primary) {
    return el(
      "button",
      {
        type: "button",
        onClick: onClick,
        style:
          "border-radius:10px;padding:8px 12px;border:1px solid " +
          (primary ? "#0f5c6b" : "#ddd6cc") +
          ";background:" +
          (primary ? "#0f5c6b" : "#fff") +
          ";color:" +
          (primary ? "#fff" : "#1c2426") +
          ";cursor:pointer;font-size:14px;",
      },
      [label]
    );
  }

  function mount() {
    if (!document.getElementById("dpdp-consent-root")) document.body.appendChild(root);
    render(false);
  }

  if (document.body) mount();
  else document.addEventListener("DOMContentLoaded", mount);

  window.DpdpConsent = {
    open: function () { render(true); },
    withdrawUrl: withdrawUrl,
  };
})();
