(function () {
  'use strict';
  var reduce = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  /* ---- мобильное меню ---- */
  var burger = document.querySelector('.burger');
  var nav = document.getElementById('nav');
  if (burger && nav) {
    burger.addEventListener('click', function () {
      var open = nav.classList.toggle('is-open');
      burger.setAttribute('aria-expanded', String(open));
      burger.setAttribute('aria-label', open ? 'Закрыть меню' : 'Открыть меню');
    });
    document.addEventListener('keydown', function (e) {
      if (e.key === 'Escape' && nav.classList.contains('is-open')) burger.click();
    });
  }

  /* ---- появление блоков при прокрутке ---- */
  var items = document.querySelectorAll('.reveal');
  if ('IntersectionObserver' in window && !reduce) {
    var io = new IntersectionObserver(function (entries) {
      entries.forEach(function (en) {
        if (en.isIntersecting) { en.target.classList.add('is-visible'); io.unobserve(en.target); }
      });
    }, { threshold: 0.12 });
    items.forEach(function (el, i) { el.style.transitionDelay = (el.classList.contains('course') ? (i % 4) * 90 : 0) + 'ms'; io.observe(el); });
  } else {
    items.forEach(function (el) { el.classList.add('is-visible'); });
  }

  /* ---- слайдер отзывов ---- */
  var slider = document.getElementById('slider');
  if (slider) {
    var track = slider.querySelector('.slider__track');
    var slides = slider.querySelectorAll('.slide');
    var dotsBoxes = slider.querySelectorAll('.dots');
    var current = 0, timer = null;

    dotsBoxes.forEach(function (box) {
      slides.forEach(function (_, i) {
        var b = document.createElement('button');
        b.type = 'button'; b.className = 'dot'; b.setAttribute('aria-label', 'Отзыв ' + (i + 1));
        b.addEventListener('click', function () { go(i); restart(); });
        box.appendChild(b);
      });
    });

    function go(i) {
      current = (i + slides.length) % slides.length;
      track.style.transform = 'translateX(-' + current * 100 + '%)';
      slider.querySelectorAll('.dot').forEach(function (d, k) {
        d.setAttribute('aria-current', String(k % slides.length === current));
      });
      slides.forEach(function (s, k) { s.setAttribute('aria-hidden', String(k !== current)); });
    }
    function restart() {
      clearInterval(timer);
      if (!reduce) timer = setInterval(function () { go(current + 1); }, 4000);
    }
    slider.querySelectorAll('.arrow').forEach(function (a) {
      a.addEventListener('click', function () { go(current + Number(a.dataset.dir)); restart(); });
    });
    slider.addEventListener('mouseenter', function () { clearInterval(timer); });
    slider.addEventListener('mouseleave', restart);
    slider.addEventListener('focusin', function () { clearInterval(timer); });
    slider.addEventListener('focusout', restart);
    slider.addEventListener('keydown', function (e) {
      if (e.key === 'ArrowLeft') { go(current - 1); restart(); }
      if (e.key === 'ArrowRight') { go(current + 1); restart(); }
    });
    go(0); restart();
  }

  /* ---- калькулятор стоимости ---- */
  var total = document.getElementById('calc-total');
  if (total) {
    var PRICE_BY_DURATION = {
      45: 1100,
      60: 1400,
      90: 1900
    };
    var TARIFF_COEFF = {
      0: 1,
      1: 1.35,
      2: 1.8
    };

    var durationEl = document.getElementById('calc-duration');
    var countEl = document.getElementById('calc-count');
    var langEl = document.getElementById('calc-lang');
    var formulaEl = document.getElementById('calc-formula');
    var shown = 0, raf = null;

    function fmt(n) {
      return n.toLocaleString('ru-RU').replace(/\u00a0|\u202f/g, ' ') + ' ₽';
    }
    function lessonsWord(n) {
      var m10 = n % 10, m100 = n % 100;
      if (m10 === 1 && m100 !== 11) return 'занятие';
      if (m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14)) return 'занятия';
      return 'занятий';
    }
    function clampCount() {
      var n = parseInt(countEl.value, 10);
      if (isNaN(n) || n < 1) return 1;
      return n;
    }
    function animateTo(target) {
      cancelAnimationFrame(raf);
      if (reduce) { shown = target; total.textContent = fmt(target); return; }
      var from = shown, t0 = null;
      function step(ts) {
        if (!t0) t0 = ts;
        var p = Math.min(1, (ts - t0) / 350);
        shown = Math.round(from + (target - from) * p);
        total.textContent = fmt(shown);
        if (p < 1) raf = requestAnimationFrame(step);
      }
      raf = requestAnimationFrame(step);
      total.classList.remove('is-bump'); void total.offsetWidth; total.classList.add('is-bump');
    }
    function calc() {
      var dur = Number(durationEl.value) || 60;
      var n = clampCount();
      var checkedTariff = document.querySelector('input[name="tariff"]:checked');
      var tariffKey = checkedTariff ? checkedTariff.value : '1';
      var coeff = TARIFF_COEFF[tariffKey] || 1;
      var basePrice = PRICE_BY_DURATION[dur] || 1400;
      var sum = Math.round(basePrice * n * coeff);

      if (formulaEl) {
        formulaEl.textContent = basePrice + ' ₽ × ' + n + ' ' + lessonsWord(n) + ' × ' + coeff;
      }
      animateTo(sum);
    }
    function setCount(n) {
      countEl.value = Math.max(1, n);
      calc();
    }

    document.getElementById('count-minus').addEventListener('click', function () { setCount(clampCount() - 1); });
    document.getElementById('count-plus').addEventListener('click', function () { setCount(clampCount() + 1); });
    countEl.addEventListener('input', calc);
    countEl.addEventListener('change', function () { countEl.value = clampCount(); calc(); });
    countEl.addEventListener('blur', function () { countEl.value = clampCount(); });
    durationEl.addEventListener('change', calc);
    if (langEl) langEl.addEventListener('change', calc);
    document.querySelectorAll('input[name="tariff"]').forEach(function (r) {
      r.addEventListener('change', calc);
    });

    calc();
  }
})();