(function () {
  'use strict';
  var form = document.getElementById('signup-form');
  if (!form) return;

  var RULES = {
    full_name: {
      el: document.getElementById('full_name'),
      check: function (v) {
        v = v.trim().replace(/\s+/g, ' ');
        if (!v) return 'Введите ФИО';
        if (!/^[А-Яа-яЁё]+(?: [А-Яа-яЁё]+)*$/.test(v)) return 'Только кириллица и пробелы';
        return '';
      }
    },
    phone: {
      el: document.getElementById('phone'),
      check: function (v) {
        if (!v.trim() || v.trim() === '+7(') return 'Введите телефон';
        if (!/^\+7\(\d{3}\)-\d{3}-\d{2}-\d{2}$/.test(v)) return 'Формат: +7(XXX)-XXX-XX-XX';
        return '';
      }
    },
    email: {
      el: document.getElementById('email'),
      check: function (v) {
        v = v.trim();
        if (!v) return 'Введите адрес электронной почты';
        if (!/^[A-Za-z0-9._%+\-]+@[A-Za-z0-9\-]+(\.[A-Za-z0-9\-]+)*\.[A-Za-z]{2,}$/.test(v)) return 'Введите корректный e-mail, например name@example.ru';
        return '';
      }
    },
    course_id: {
      el: document.getElementById('course_id'),
      check: function (v) { return v ? '' : 'Выберите курс'; }
    },
    consent: {
      el: document.getElementById('consent'),
      check: function () { return RULES.consent.el.checked ? '' : 'Необходимо согласие на обработку персональных данных'; }
    }
  };
  var ORDER = ['full_name', 'phone', 'email', 'course_id', 'consent'];
  var touched = {};

  function showError(name, msg) {
    var box = form.querySelector('[data-field="' + name + '"]');
    var err = document.getElementById(name + '-error');
    var el = RULES[name].el;
    err.textContent = msg;
    box.classList.toggle('has-error', !!msg);
    if (msg) el.setAttribute('aria-invalid', 'true'); else el.removeAttribute('aria-invalid');
  }
  function validate(name) {
    var msg = RULES[name].check(RULES[name].el.value);
    showError(name, msg);
    return !msg;
  }


  var phone = RULES.phone.el;
  function formatPhone(digits) {
    var out = '+7(' + digits.slice(0, 3);
    if (digits.length >= 3) out += ')';
    if (digits.length > 3) out += '-' + digits.slice(3, 6);
    if (digits.length > 6) out += '-' + digits.slice(6, 8);
    if (digits.length > 8) out += '-' + digits.slice(8, 10);
    return out;
  }
  phone.addEventListener('focus', function () { if (!phone.value) phone.value = '+7('; });
  phone.addEventListener('blur', function () { if (phone.value === '+7(') { phone.value = ''; } });
  phone.addEventListener('input', function (e) {
    var prev = phone.dataset.prev || '';
    var digits = phone.value.replace(/\D/g, '');
    if (phone.value.indexOf('+7') === 0) digits = digits.slice(1);
  
    if (digits.length > 10 && (digits[0] === '7' || digits[0] === '8')) digits = digits.slice(1);
    digits = digits.slice(0, 10);
    var formatted = formatPhone(digits);
    if (e.inputType === 'deleteContentBackward' && formatted.length >= prev.length && digits.length) {
      digits = digits.slice(0, -1);
      formatted = formatPhone(digits);
    }
    phone.value = digits.length || e.inputType !== 'deleteContentBackward' ? formatted : '+7(';
    phone.dataset.prev = phone.value;
  });

 
  ORDER.forEach(function (name) {
    var el = RULES[name].el;
    var evt = (el.type === 'checkbox' || el.tagName === 'SELECT') ? 'change' : 'input';
    el.addEventListener('blur', function () { touched[name] = true; validate(name); });
    el.addEventListener(evt, function () { if (touched[name] || el.getAttribute('aria-invalid')) validate(name); });
  });


  var key = new URLSearchParams(location.search).get('course');
  if (key) {
    var opt = RULES.course_id.el.querySelector('option[data-key="' + key + '"]');
    if (opt) RULES.course_id.el.value = opt.value;
  }

  var statusBox = document.getElementById('form-status');
  var btn = document.getElementById('submit-btn');

  form.addEventListener('submit', function (e) {
    e.preventDefault();
    statusBox.hidden = true;
    var firstBad = null;
    ORDER.forEach(function (name) {
      touched[name] = true;
      if (!validate(name) && !firstBad) firstBad = RULES[name].el;
    });
    if (firstBad) { firstBad.focus(); return; }

    var payload = {
      full_name: RULES.full_name.el.value.trim().replace(/\s+/g, ' '),
      phone: phone.value,
      email: RULES.email.el.value.trim(),
      course_id: Number(RULES.course_id.el.value),
      consent: true
    };
    btn.disabled = true; btn.textContent = 'Отправляем…';

    fetch('../server/save.php', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', 'Accept': 'application/json' },
      body: JSON.stringify(payload)
    })
      .then(function (r) { return r.json().then(function (j) { return { status: r.status, body: j }; }); })
      .then(function (res) {
        if (res.body && res.body.ok) {
          document.getElementById('form-wrap').hidden = true;
          document.getElementById('success').hidden = false;
          document.getElementById('success').scrollIntoView({ behavior: 'smooth', block: 'center' });
          return;
        }
        if (res.body && res.body.errors) {
          Object.keys(res.body.errors).forEach(function (n) { if (RULES[n]) showError(n, res.body.errors[n]); });
        }
        throw new Error((res.body && res.body.message) || 'Ошибка сервера');
      })
      .catch(function (err) {
        console.error(err);
        statusBox.textContent = 'Не удалось сохранить заявку. Попробуйте ещё раз чуть позже.';
        statusBox.hidden = false;
      })
      .then(function () { btn.disabled = false; btn.textContent = 'Записаться'; });
  });
})();

