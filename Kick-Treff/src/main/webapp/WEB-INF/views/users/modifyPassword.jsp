<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<c:set var="ctx" value="${pageContext.request.contextPath}" />

<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=1920">
<title>새 비밀번호 설정 · KICK-TREFF</title>

<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>

<link rel="stylesheet"
      href="https://fonts.googleapis.com/css2?family=Anton&family=Barlow+Condensed:wght@400;600;700;800&family=DM+Sans:wght@400;500;600&family=DM+Mono:wght@400;500&display=swap">

<link rel="stylesheet"
      href="https://cdn.jsdelivr.net/gh/orioncactus/pretendard@v1.3.9/dist/web/static/pretendard.min.css">

<link rel="stylesheet" href="${ctx}/css/base.css">
<link rel="stylesheet" href="${ctx}/css/layout.css">
<link rel="stylesheet" href="${ctx}/css/components.css">
<link rel="stylesheet" href="${ctx}/css/pages/find-account.css">
</head>

<body class="find-body">

<!-- NAV -->
<header class="bs-navbar">
  <a class="bs-nav-logo" href="${ctx}/">
    <span class="bs-nav-wordmark">
      KICK<span class="lime">-</span>TREFF
    </span>
  </a>

  <div class="bs-nav-right">
  <a class="bs-btn bs-btn-outline-red bs-btn-xs" href="${ctx}/user/logout.do" onclick="alert('정상적으로 로그아웃 되었습니다.');">로그아웃</a>
  </div>
</header>

<!-- PAGE -->
<div class="fa-page">

  <!-- LEFT -->
  <aside class="fa-left-panel">

    <div>
      <div class="fa-left-eyebrow">ACCOUNT · SECURITY</div>

      <h1 class="fa-left-title">
        RESET<br>
        YOUR<br>
        <span class="inv">PASSWORD</span>
      </h1>

      <p class="fa-left-desc">
        안전한 새 비밀번호를 설정하여<br>
        계정을 다시 보호하세요.
      </p>

      <div class="fa-step-list">

        <div class="fa-step-item on">
          <div class="fa-step-num">01</div>

          <div class="fa-step-body">
            <div class="fa-step-title">본인 인증 완료</div>
            <div class="fa-step-desc">
              계정 확인이 정상적으로 완료되었습니다.
            </div>
          </div>
        </div>

        <div class="fa-step-item on">
          <div class="fa-step-num">02</div>

          <div class="fa-step-body">
            <div class="fa-step-title">새 비밀번호 설정</div>
            <div class="fa-step-desc">
              새로운 비밀번호를 입력하세요.
            </div>
          </div>
        </div>

        <div class="fa-step-item muted">
          <div class="fa-step-num">03</div>

          <div class="fa-step-body">
            <div class="fa-step-title">로그인 재시도</div>
            <div class="fa-step-desc">
              변경 완료 후 다시 로그인하세요.
            </div>
          </div>
        </div>

      </div>
    </div>

    <div class="fa-left-bottom">
      <div class="fa-safe-title">SECURITY POLICY</div>

      <p>
        기존 비밀번호는 확인할 수 없으며<br>
        새 비밀번호 재설정 방식으로만 처리됩니다.
      </p>
    </div>

  </aside>

  <!-- CENTER -->
  <main class="fa-center-panel">

    <div class="fa-form-accent"></div>

    <div class="fa-form-header">
      <div class="fa-form-eyebrow">Password Reset</div>

      <h2 class="fa-form-title">
        새 비밀번호 설정
      </h2>

      <p class="fa-form-desc">
        안전한 비밀번호로 변경 후 다시 로그인하세요.
      </p>
    </div>

    <!-- RESULT MESSAGE -->
    <c:if test="${not empty resultMsg}">
      <div class="fa-alert success">
        ✓ <c:out value="${resultMsg}" />
      </div>
    </c:if>

    <c:if test="${not empty errorMsg}">
      <div class="fa-alert danger">
        ✕ <c:out value="${errorMsg}" />
      </div>
    </c:if>

    <!-- RESET FORM -->
    <form class="fa-form reset"
          method="post"
          action="${ctx}/users/resetPassword.do">

      <input type="hidden"
             name="resetKey"
             value="<c:out value='${resetKey}'/>">

      <input type="hidden"
             name="login_id"
             value="<c:out value='${verifiedLoginId}'/>">
             
      <input type="hidden"
             name="is_logged"
             value="1">

      <div class="fa-reset-head">
        <div class="fa-reset-title">
          새 비밀번호 입력
        </div>

        <div class="fa-reset-desc">
          확인된 계정 :
          <strong>
            <c:out value="${verifiedLoginId}" />
          </strong>
        </div>
      </div>

      <!-- NEW PASSWORD -->
      <div class="fa-field">
        <label class="fa-label" for="newPasswd">
          새 비밀번호 <span>*</span>
        </label>

        <div class="fa-input-wrap">
          <input class="fa-input"
                 type="password"
                 id="newPasswd"
                 name="newPasswd"
                 placeholder="영문 + 숫자 + 특수문자 포함 8자 이상"
                 maxlength="50"
                 autocomplete="new-password"
                 required>

          <span class="fa-input-icon">●</span>
        </div>

        <div class="fa-pw-meter">
          <span class="bar"></span>
          <span class="bar"></span>
          <span class="bar"></span>
          <span class="bar"></span>
        </div>

        <div id="pwStrengthMsg" class="fa-help">
          비밀번호 정책을 만족해야 합니다.
        </div>
      </div>
 
      <!-- CONFIRM -->
      <div class="fa-field">
        <label class="fa-label" for="newPasswdCheck">
          새 비밀번호 확인 <span>*</span>
        </label>

        <div class="fa-input-wrap">
          <input class="fa-input"
                 type="password"
                 id="newPasswdCheck"
                 name="newPasswdCheck"
                 placeholder="비밀번호를 다시 입력하세요"
                 maxlength="50"
                 autocomplete="new-password"
                 required>

          <span class="fa-input-icon">●</span>
        </div>

        <div id="pwMatchMsg" class="fa-help">
          동일한 비밀번호를 입력하세요.
        </div>
      </div>

      <button type="submit" class="fa-submit-btn">
        ▶ 비밀번호 변경
      </button>

    </form>

  </main>

  <!-- RIGHT -->
  <aside class="fa-right-panel">

    <div class="fa-right-eyebrow">PASSWORD GUIDE</div>

    <div class="fa-guide-card highlight">
      <div class="fg-num">01</div>

      <div class="fg-body">
        <div class="fg-title">강력한 비밀번호 사용</div>

        <div class="fg-desc">
          영문, 숫자, 특수문자를 조합해 설정하세요.
        </div>
      </div>
    </div>

    <div class="fa-guide-card">
      <div class="fg-num">02</div>

      <div class="fg-body">
        <div class="fg-title">기존 비밀번호 사용 금지</div>

        <div class="fg-desc">
          이전에 사용했던 비밀번호는 피해주세요.
        </div>
      </div>
    </div>

    <div class="fa-guide-card">
      <div class="fg-num">03</div>

      <div class="fg-body">
        <div class="fg-title">주기적 변경 권장</div>

        <div class="fg-desc">
          계정 보안을 위해 정기적으로 변경하세요.
        </div>
      </div>
    </div>

    <div class="fa-policy-box">
      <div class="fp-title">PASSWORD POLICY</div>

      <ul>
        <li>최소 8자 이상</li>
        <li>영문 + 숫자 + 특수문자 포함</li>
        <li>기존 비밀번호 사용 불가</li>
        <li>변경 후 재로그인 필요</li>
      </ul>
    </div>

  </aside>

</div>

<script>
(function() {

  const newPw = document.getElementById('newPasswd');
  const newPwCheck = document.getElementById('newPasswdCheck');

  const strengthMsg = document.getElementById('pwStrengthMsg');
  const matchMsg = document.getElementById('pwMatchMsg');

  const meterBars = document.querySelectorAll('.fa-pw-meter .bar');

  function scorePassword(value) {
    let score = 0;

    if (value.length >= 8) score++;
    if (/[A-Za-z]/.test(value)) score++;
    if (/[0-9]/.test(value)) score++;
    if (/[^A-Za-z0-9]/.test(value)) score++;

    return score;
  }

  function renderStrength() {

    const value = newPw.value;
    const score = scorePassword(value);

    meterBars.forEach(function(bar, index) {

      bar.className = 'bar';

      if (index < score) {
        bar.classList.add(
          score < 3 ? 'weak'
          : score < 4 ? 'mid'
          : 'strong'
        );
      }
    });

    if (value.length === 0) {

      strengthMsg.textContent =
        '비밀번호 정책을 만족해야 합니다.';

      strengthMsg.className = 'fa-help';

      newPw.classList.remove('error', 'success');

    } else if (score < 4) {

      strengthMsg.textContent =
        '영문, 숫자, 특수문자를 포함한 8자 이상이어야 합니다.';

      strengthMsg.className = 'fa-help err';

      newPw.classList.add('error');
      newPw.classList.remove('success');

    } else {

      strengthMsg.textContent =
        '사용 가능한 비밀번호입니다.';

      strengthMsg.className = 'fa-help ok';

      newPw.classList.add('success');
      newPw.classList.remove('error');
    }

    renderMatch();
  }

  function renderMatch() {

    if (newPwCheck.value.length === 0) {

      matchMsg.textContent =
        '동일한 비밀번호를 입력하세요.';

      matchMsg.className = 'fa-help';

      newPwCheck.classList.remove('error', 'success');

    } else if (newPw.value !== newPwCheck.value) {

      matchMsg.textContent =
        '비밀번호가 일치하지 않습니다.';

      matchMsg.className = 'fa-help err';

      newPwCheck.classList.add('error');
      newPwCheck.classList.remove('success');

    } else {

      matchMsg.textContent =
        '비밀번호가 일치합니다.';

      matchMsg.className = 'fa-help ok';

      newPwCheck.classList.add('success');
      newPwCheck.classList.remove('error');
    }
  }

  document.querySelector('.reset').addEventListener('submit', function(event) {

    const score = scorePassword(newPw.value);

    if (score < 4 || newPw.value !== newPwCheck.value) {
      event.preventDefault();
      alert('비밀번호 조건 또는 일치 여부를 확인하세요.');
    }
  });

  newPw.addEventListener('input', renderStrength);
  newPwCheck.addEventListener('input', renderMatch);

})();
</script>

</body>
</html>