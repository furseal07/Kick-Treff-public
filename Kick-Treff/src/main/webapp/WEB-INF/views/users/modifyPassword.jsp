<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<c:set var="ctx" value="${pageContext.request.contextPath}" />

<c:set var="pageTitle" value="비밀번호 변경" />
<c:set var="activeNav" value="" />
<c:set var="pageCss" value="find-account.css?v=6" />
<c:set var="bodyClass" value="find-body" />
<c:set var="mainClass" value="find-main" />
<c:set var="hideFooter" value="${true}" />

<%-- 표시용 계정 정보 fallback --%>
<c:set var="accountId" value="${sessionScope.loginUser.login_id}" />

<c:if test="${empty accountId and not empty sessionScope.user_id}">
  <c:set var="accountId" value="${sessionScope.user_id}" />
</c:if>

<c:if test="${empty accountId}">
  <c:set var="accountId" value="현재 로그인 계정" />
</c:if>

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="fa-page fa-password-page">

  <%-- LEFT VISUAL --%>
  <aside class="fa-left-panel">
    <div class="fa-left-top">
      <div class="fa-left-eyebrow">계정 보안 센터</div>

      <h1 class="fa-left-title">
        CHANGE<br>
        YOUR<br>
        <span class="inv">PASSWORD</span>
      </h1>

      <p class="fa-left-desc">
        안전한 새 비밀번호를 설정하여<br>
        계정을 다시 보호하세요.
      </p>

      <div class="fa-step-list">

        <div class="fa-step-item on">
          <span class="fa-step-num">01</span>

          <span class="fa-step-body">
            <span class="fa-step-title">로그인 확인</span>
            <span class="fa-step-desc">
              현재 로그인된 계정의 비밀번호를 변경합니다.
            </span>
          </span>
        </div>

        <div class="fa-step-item on">
          <span class="fa-step-num">02</span>

          <span class="fa-step-body">
            <span class="fa-step-title">새 비밀번호 설정</span>
            <span class="fa-step-desc">
              영문, 숫자, 특수문자를 포함한 새 비밀번호를 입력하세요.
            </span>
          </span>
        </div>

        <div class="fa-step-item muted">
          <span class="fa-step-num">03</span>

          <span class="fa-step-body">
            <span class="fa-step-title">변경 완료</span>
            <span class="fa-step-desc">
              변경 후 마이페이지로 이동합니다.
            </span>
          </span>
        </div>

      </div>
    </div>

    <div class="fa-left-bottom">
      <div class="fa-safe-title">보안 안내</div>

      <p>
        기존 비밀번호와 동일한 값은 사용할 수 없습니다.
        비밀번호는 암호화되어 저장됩니다.
      </p>
    </div>
  </aside>

  <%-- CENTER FORM --%>
  <main class="fa-center-panel">

    <div class="fa-form-accent"></div>

    <div class="fa-form-header">
      <div class="fa-form-eyebrow">Account Security</div>

      <h2 class="fa-form-title">
        비밀번호 변경
      </h2>

      <p class="fa-form-desc">
        새 비밀번호를 입력하고 계정 보안을 업데이트하세요.
      </p>
    </div>

    <%-- RESULT MESSAGE --%>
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

    <section class="fa-panel on fa-password-panel">

      <form class="fa-form reset fa-password-change-form"
            method="post"
            action="${ctx}/users/resetPassword.do"
            data-form-type="reset">

        <%-- 로그인 상태 비밀번호 변경 --%>
        <input type="hidden" name="is_logged" value="1">

        <div class="fa-panel-head">
          <div class="fa-panel-num">01</div>

          <div>
            <div class="fa-panel-title">새 비밀번호 설정</div>

            <div class="fa-panel-sub">
              변경 계정:
              <strong>
                <c:out value="${accountId}" />
              </strong>
            </div>
          </div>
        </div>

        <%-- NEW PASSWORD --%>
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

        <%-- CONFIRM PASSWORD --%>
        <div class="fa-field">
          <label class="fa-label" for="newPasswdCheck">
            새 비밀번호 확인 <span>*</span>
          </label>

          <div class="fa-input-wrap">
            <input class="fa-input"
                   type="password"
                   id="newPasswdCheck"
                   name="newPasswdCheck"
                   placeholder="새 비밀번호를 다시 입력하세요"
                   maxlength="50"
                   autocomplete="new-password"
                   required>

            <span class="fa-input-icon">●</span>
          </div>

          <div id="pwMatchMsg" class="fa-help">
            위 비밀번호와 동일하게 입력하세요.
          </div>
        </div>

        <button type="submit" class="fa-submit-btn">
          비밀번호 변경
        </button>

      </form>

    </section>

    <div class="fa-footer-links">
      <a href="${ctx}/users/myPage.do">마이페이지</a>
      <span></span>
      <a href="${ctx}/com/cs/main.do">고객센터</a>
    </div>

  </main>

  <%-- RIGHT GUIDE --%>
  <aside class="fa-right-panel">

    <div class="fa-right-eyebrow">PASSWORD GUIDE</div>

    <div class="fa-guide-list">

      <article class="fa-guide-card highlight" data-guide-card>
        <div class="fg-num">01</div>

        <div class="fg-body">
			<div class="fg-title">8자 이상 입력</div>
			
			<div class="fg-desc">
			  새 비밀번호는 최소 8자 이상이어야 합니다.
			</div>
        </div>
      </article>

      <article class="fa-guide-card" data-guide-card>
        <div class="fg-num">02</div>

        <div class="fg-body">
			<div class="fg-title">문자 조합 확인</div>
			
			<div class="fg-desc">
			  영문, 숫자, 특수문자를 모두 포함해야 합니다.
			</div>
        </div>
      </article>

      <article class="fa-guide-card" data-guide-card>
        <div class="fg-num">03</div>

        <div class="fg-body">
		<div class="fg-title">비밀번호 일치</div>
		
		<div class="fg-desc">
		  새 비밀번호와 확인 입력값이 일치해야 합니다.
		</div>
        </div>
      </article>

    </div>

    <div class="fa-policy-box">
      <div class="fp-title">비밀번호 정책</div>

      <ul>
        <li>최소 8자 이상</li>
        <li>영문, 숫자, 특수문자 조합</li>
        <li>기존 비밀번호와 동일한 값 사용 불가</li>
        <li>변경 후 계정 보안 상태 즉시 반영</li>
      </ul>
    </div>

    <a class="fa-help-link" href="${ctx}/com/inquiry/inquiryWriteForm.do">
      1:1 문의로 도움받기 →
    </a>

  </aside>

</div>

<script>
(function() {

  const newPw = document.getElementById('newPasswd');
  const newPwCheck = document.getElementById('newPasswdCheck');

  const strengthMsg = document.getElementById('pwStrengthMsg');
  const matchMsg = document.getElementById('pwMatchMsg');

  const meterBars = document.querySelectorAll('.fa-pw-meter .bar');
  const form = document.querySelector('.fa-password-change-form');

  if (!newPw || !newPwCheck || !strengthMsg || !matchMsg || !form) {
    return;
  }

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
      strengthMsg.textContent = '비밀번호 정책을 만족해야 합니다.';
      strengthMsg.className = 'fa-help';

      newPw.classList.remove('error', 'success');
    } else if (score < 4) {
      strengthMsg.textContent = '영문, 숫자, 특수문자를 포함한 8자 이상이어야 합니다.';
      strengthMsg.className = 'fa-help err';

      newPw.classList.add('error');
      newPw.classList.remove('success');
    } else {
      strengthMsg.textContent = '사용 가능한 비밀번호입니다.';
      strengthMsg.className = 'fa-help ok';

      newPw.classList.add('success');
      newPw.classList.remove('error');
    }

    renderMatch();
  }

  function renderMatch() {
    if (newPwCheck.value.length === 0) {
      matchMsg.textContent = '위 비밀번호와 동일하게 입력하세요.';
      matchMsg.className = 'fa-help';

      newPwCheck.classList.remove('error', 'success');
    } else if (newPw.value !== newPwCheck.value) {
      matchMsg.textContent = '비밀번호가 일치하지 않습니다.';
      matchMsg.className = 'fa-help err';

      newPwCheck.classList.add('error');
      newPwCheck.classList.remove('success');
    } else {
      matchMsg.textContent = '비밀번호가 일치합니다.';
      matchMsg.className = 'fa-help ok';

      newPwCheck.classList.add('success');
      newPwCheck.classList.remove('error');
    }
  }

  form.addEventListener('submit', function(event) {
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

<script>
(function() {

  const passwordPage = document.querySelector('.fa-password-page');

  if (!passwordPage) {
    return;
  }

  const prefersReducedMotion = window.matchMedia &&
    window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  if (!prefersReducedMotion) {

    /*
     * 좌우 패널 마우스 반응 효과
     * - 마우스 위치에 따라 빛 위치 이동
     * - 아주 약한 3D tilt
     */
    const motionPanels = passwordPage.querySelectorAll('.fa-left-panel, .fa-right-panel');

    motionPanels.forEach(function(panel) {

      panel.addEventListener('pointermove', function(event) {
        const rect = panel.getBoundingClientRect();

        const x = (event.clientX - rect.left) / rect.width;
        const y = (event.clientY - rect.top) / rect.height;

        const rotateY = (x - 0.5) * 7;
        const rotateX = (0.5 - y) * 7;

        panel.style.setProperty('--fx-x', (x * 100).toFixed(1) + '%');
        panel.style.setProperty('--fx-y', (y * 100).toFixed(1) + '%');
        panel.style.setProperty('--fx-rx', rotateX.toFixed(2) + 'deg');
        panel.style.setProperty('--fx-ry', rotateY.toFixed(2) + 'deg');
      });

      panel.addEventListener('pointerleave', function() {
        panel.style.setProperty('--fx-x', '50%');
        panel.style.setProperty('--fx-y', '35%');
        panel.style.setProperty('--fx-rx', '0deg');
        panel.style.setProperty('--fx-ry', '0deg');
      });

    });
  }


  /*
   * 입력 포커스에 따라 왼쪽 단계 카드 강조
   */
  const newPw = document.getElementById('newPasswd');
  const newPwCheck = document.getElementById('newPasswdCheck');

  const stepItems = passwordPage.querySelectorAll('.fa-step-item');

  function setCurrentStep(index) {
    stepItems.forEach(function(item, itemIndex) {
      item.classList.toggle('is-current', itemIndex === index);
    });
  }

  if (newPw) {
    newPw.addEventListener('focus', function() {
      setCurrentStep(1);
    });
  }

  if (newPwCheck) {
    newPwCheck.addEventListener('focus', function() {
      setCurrentStep(2);
    });
  }


  /*
   * 비밀번호 입력 상태에 따라 오른쪽 가이드 카드 활성화
   * 01: 8자 이상
   * 02: 영문 + 숫자 + 특수문자 조합
   * 03: 확인 비밀번호 일치
   */
  const guideCards = passwordPage.querySelectorAll('[data-guide-card]');

  function syncGuideCards() {
    if (!newPw || !newPwCheck || guideCards.length === 0) {
      return;
    }

    const pw = newPw.value;
    const pwCheck = newPwCheck.value;

    const hasLength = pw.length >= 8;
    const hasMix =
      /[A-Za-z]/.test(pw) &&
      /[0-9]/.test(pw) &&
      /[^A-Za-z0-9]/.test(pw);

    const hasMatch = pw.length > 0 && pw === pwCheck;

    const states = [hasLength, hasMix, hasMatch];

    guideCards.forEach(function(card, index) {
      card.classList.toggle('is-active', Boolean(states[index]));
    });

    if (hasMatch) {
      setCurrentStep(2);
    }
  }

  if (newPw) {
    newPw.addEventListener('input', syncGuideCards);
  }

  if (newPwCheck) {
    newPwCheck.addEventListener('input', syncGuideCards);
  }

  syncGuideCards();

})();
</script>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>