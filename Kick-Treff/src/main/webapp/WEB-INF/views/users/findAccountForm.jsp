<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%--
  ════════════════════════════════════════════════════════════════
   COM-AUTH-03 · findAccountForm.jsp
   아이디 / 비밀번호 찾기 화면

   추천 URL:
     GET  /users/findAccountForm.do
     POST /users/findId.do
     POST /users/findPasswordCheck.do
     POST /users/resetPassword.do

   이 페이지는 로그인/회원가입과 같은 비로그인 전용 풀-블리드 레이아웃이다.
   header/footer JSP를 include하지 않는다.
  ════════════════════════════════════════════════════════════════
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="tab" value="id" />
<c:if test="${param.tab eq 'pw'}"><c:set var="tab" value="pw" /></c:if>
<c:if test="${not empty requestScope.activeTab}"><c:set var="tab" value="${requestScope.activeTab}" /></c:if>

<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=1920">
<title>아이디 · 비밀번호 찾기 · KICK-TREFF</title>

<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link rel="stylesheet"
      href="https://fonts.googleapis.com/css2?family=Anton&family=Barlow+Condensed:wght@400;600;700;800&family=DM+Sans:wght@400;500;600&family=DM+Mono:wght@400;500&display=swap">
<link rel="stylesheet"
      href="https://cdn.jsdelivr.net/gh/orioncactus/pretendard@v1.3.9/dist/web/static/pretendard.min.css">

<link rel="stylesheet" href="${ctx}/css/base.css">
<link rel="stylesheet" href="${ctx}/css/pages/find-account.css">
<script type="text/javascript" src="${pageContext.request.contextPath}/js/jquery-3.7.1.min.js"></script>
<script type="text/javascript">
$(function(){
	$('.findId').submit(function(event){
		event.preventDefault();

		$.ajax({
			url: 'findId.do',
			type: 'post',
			data: {
				name: $('#findIdName').val(),
				email: $('#findIdEmail').val(),
				phone: $('#findIdPhone').val()
			},
			dataType:'json',

			success: function(param){
				if(param.result == "found"){
					alert("아이디는 " + param.id + "입니다");

					$('#findPwLoginId').val(param.id);
					$('#id_field').val(param.id);
					$('#findPwName').val($('#findIdName').val());
					$('#findPwEmail').val($('#findIdEmail').val());
					$('#findPwPhone').val($('#findIdPhone').val());

				}else{
					alert("입력하신 정보에 해당하는 아이디를 찾지 못했습니다.");
				}
			},

			error: function(){
				alert("네트워크 에러 발생");
			}
		});
	});
});
	

</script>
</head>

<body class="find-body">

<%-- ══════════════════ NAVIGATION ══════════════════ --%>
<header class="fa-nav">
  <a class="fa-nav-logo" href="${ctx}/main/main.do">
    <span class="fa-wordmark">KICK<span class="lime">-</span>TREFF</span>
  </a>

  <nav class="fa-nav-links">
    <a class="fa-nl" href="${ctx}/main/main.do">홈</a>
    <a class="fa-nl" href="${ctx}/about.do">서비스 소개</a>
    <a class="fa-nl" href="${ctx}/com/match/list.do">매치</a>
    <a class="fa-nl" href="${ctx}/user/team/createForm.do">팀</a>
    <a class="fa-nl" href="${ctx}/rank/list.do">랭킹</a>
    <a class="fa-nl" href="${ctx}/community/list.do">커뮤니티</a>
  </nav>

  <div class="fa-nav-right">
    <a class="fa-btn-login" href="${ctx}/users/loginUserForm.do">로그인</a>
    <a class="fa-btn-join" href="${ctx}/users/registerUserForm.do">회원가입</a>
  </div>
</header>

<%-- ══════════════════ TICKER ══════════════════ --%>
<div class="fa-ticker-wrap">
  <div class="fa-ticker-inner">
    <div class="t-item"><span class="t-label">MATCH</span><span class="t-val">서울FC 3:1 강남UTD</span></div><div class="t-div"></div>
    <div class="t-item"><span class="t-label">이번주 MOM</span><span class="t-val">축구왕최강자 · 서울FC · 득표 12회</span></div><div class="t-div"></div>
    <div class="t-item"><span class="t-label">KICK-TREFF</span><span class="t-val">계정 정보를 안전하게 복구하세요</span></div><div class="t-div"></div>
    <div class="t-item"><span class="t-label">SECURE</span><span class="t-val">본인 확인 정보가 모두 일치해야 조회됩니다</span></div><div class="t-div"></div>
    <div class="t-item"><span class="t-label">MATCH</span><span class="t-val">서울FC 3:1 강남UTD</span></div><div class="t-div"></div>
    <div class="t-item"><span class="t-label">이번주 MOM</span><span class="t-val">축구왕최강자 · 서울FC · 득표 12회</span></div><div class="t-div"></div>
    <div class="t-item"><span class="t-label">KICK-TREFF</span><span class="t-val">계정 정보를 안전하게 복구하세요</span></div><div class="t-div"></div>
    <div class="t-item"><span class="t-label">SECURE</span><span class="t-val">본인 확인 정보가 모두 일치해야 조회됩니다</span></div>
  </div>
</div>

<%-- ══════════════════ PAGE ══════════════════ --%>
<div class="fa-page">

  <%-- LEFT VISUAL --%>
  <aside class="fa-left-panel">
    <div>
      <div class="fa-left-eyebrow">COM · AUTH · RECOVERY</div>
      <h1 class="fa-left-title">
        FIND<br>
        YOUR<br>
        <span class="inv">ACCOUNT</span>
      </h1>
      <p class="fa-left-desc">
        가입 시 입력한 본인 확인 정보로<br>
        아이디를 찾거나 비밀번호를 재설정하세요.
      </p>

      <div class="fa-step-list">
        <div class="fa-step-item on" data-side-step="id">
          <div class="fa-step-num">01</div>
          <div class="fa-step-body">
            <div class="fa-step-title">아이디 찾기</div>
            <div class="fa-step-desc">이름 · 이메일 · 전화번호 일치 시 마스킹된 아이디 제공</div>
          </div>
        </div>
        <div class="fa-step-item" data-side-step="pw">
          <div class="fa-step-num">02</div>
          <div class="fa-step-body">
            <div class="fa-step-title">비밀번호 찾기</div>
            <div class="fa-step-desc">아이디 포함 4개 정보 확인 후 새 비밀번호 설정</div>
          </div>
        </div>
        <div class="fa-step-item muted">
          <div class="fa-step-num">03</div>
          <div class="fa-step-body">
            <div class="fa-step-title">로그인 재시도</div>
            <div class="fa-step-desc">복구 완료 후 자동 로그인 없이 로그인 화면으로 이동</div>
          </div>
        </div>
      </div>
    </div>

    <div class="fa-left-bottom">
      <div class="fa-safe-title">SECURITY POLICY</div>
      <p>
        계정 보호를 위해 입력 정보가 모두 일치할 때만 결과를 표시합니다.<br>
        비밀번호는 평문으로 안내하지 않고 재설정 방식으로 처리합니다.
      </p>
    </div>
  </aside>

  <%-- CENTER FORM --%>
  <main class="fa-center-panel">
    <div class="fa-form-accent"></div>

    <div class="fa-form-header">
      <div class="fa-form-eyebrow">Account Recovery</div>
      <h2 class="fa-form-title">아이디 · 비밀번호 찾기</h2>
      <p class="fa-form-desc">
        회원가입 시 등록한 정보와 일치하는 계정만 조회됩니다.
      </p>
    </div>

    <div class="fa-tabs" role="tablist" aria-label="계정 찾기 탭">
      <button type="button" class="fa-tab ${tab eq 'id' ? 'on' : ''}" data-tab="id">아이디 찾기</button>
      <button type="button" class="fa-tab ${tab eq 'pw' ? 'on' : ''}" data-tab="pw">비밀번호 찾기</button>
    </div>

    <%-- 공통 메시지 --%>
    <c:if test="${not empty resultMsg}">
      <div class="fa-alert success">✓ <c:out value="${resultMsg}" /></div>
    </c:if>
    <c:if test="${not empty errorMsg}">
      <div class="fa-alert danger">✕ <c:out value="${errorMsg}" /></div>
    </c:if>

    <%-- ID FIND FORM --%>
    <section class="fa-panel ${tab eq 'id' ? 'on' : ''}" id="idPanel">
      <form class="fa-form findId" method="post" action="${ctx}/users/findId.do" data-form-type="id">
        <div class="fa-panel-head">
          <div class="fa-panel-num">01</div>
          <div>
            <div class="fa-panel-title">아이디 찾기</div>
            <div class="fa-panel-sub">이름, 이메일, 전화번호가 모두 일치해야 합니다.</div>
          </div>
        </div>

        <c:if test="${not empty findIdErrorMsg}">
          <div class="fa-inline-error">✕ <c:out value="${findIdErrorMsg}" /></div>
        </c:if>

        <div class="fa-field">
          <label class="fa-label" for="findIdName">이름 <span>*</span></label>
          <div class="fa-input-wrap">
            <input class="fa-input" type="text" id="findIdName" name="name"
                   placeholder="실명을 입력하세요"
                   value="<c:out value='${param.name}'/>"
                   maxlength="50" autocomplete="name" required>
            <span class="fa-input-icon">◎</span>
          </div>
          <div class="fa-help">회원가입 시 입력한 실명과 동일해야 합니다.</div>
        </div>

        <div class="fa-field">
          <label class="fa-label" for="findIdEmail">이메일 <span>*</span></label>
          <div class="fa-input-wrap">
            <input class="fa-input" type="email" id="findIdEmail" name="email"
                   placeholder="example@email.com"
                   value="<c:out value='${param.email}'/>"
                   maxlength="100" autocomplete="email" required>
            <span class="fa-input-icon">@</span>
          </div>
          <div class="fa-help">등록된 이메일 주소를 입력하세요.</div>
        </div>

        <div class="fa-field">
          <label class="fa-label" for="findIdPhone">전화번호 <span>*</span></label>
          <div class="fa-input-wrap">
            <input class="fa-input js-phone" type="tel" id="findIdPhone" name="phone"
                   placeholder="010-0000-0000"
                   value="<c:out value='${param.phone}'/>"
                   maxlength="15" autocomplete="tel" required>
            <span class="fa-input-icon">☎</span>
          </div>
          <div class="fa-help">숫자만 입력해도 자동으로 하이픈이 적용됩니다.</div>
        </div>

        <button type="submit" class="fa-submit-btn">▶ 아이디 찾기</button>
      </form>

      <c:if test="${not empty maskedLoginId}">
        <div class="fa-result-card">
          <div class="fa-result-kicker">FOUND LOGIN ID</div>
          <div class="fa-result-main"><c:out value="${maskedLoginId}" /></div>
          <div class="fa-result-desc">보안을 위해 일부 문자가 마스킹되어 표시됩니다.</div>
          <a class="fa-result-link" href="${ctx}/users/loginUserForm.do">로그인 화면으로 이동 →</a>
        </div>
      </c:if>
    </section>

    <%-- PW FIND FORM --%>
    <section class="fa-panel ${tab eq 'pw' ? 'on' : ''}" id="pwPanel">
      <form class="fa-form findPw" method="post" action="${ctx}/users/findPasswordCheck.do" data-form-type="pw">
        <div class="fa-panel-head">
          <div class="fa-panel-num">02</div>
          <div>
            <div class="fa-panel-title">비밀번호 찾기</div>
            <div class="fa-panel-sub">아이디, 이름, 이메일, 전화번호 확인 후 재설정합니다.</div>
          </div>
        </div>

        <c:if test="${not empty findPwErrorMsg}">
          <div class="fa-inline-error">✕ <c:out value="${findPwErrorMsg}" /></div>
        </c:if>

        <div class="fa-field">
          <label class="fa-label" for="findPwLoginId">아이디 <span>*</span></label>
          <div class="fa-input-wrap">
            <input class="fa-input" type="text" id="findPwLoginId" name="login_id"
                   placeholder="아이디를 입력하세요"
                   value="<c:out value='${param.login_id}'/>"
                   maxlength="20" autocomplete="username" required>
            <span class="fa-input-icon">ID</span>
          </div>
        </div>

        <div class="fa-field two">
          <div>
            <label class="fa-label" for="findPwName">이름 <span>*</span></label>
            <div class="fa-input-wrap">
              <input class="fa-input" type="text" id="findPwName" name="name"
                     placeholder="실명"
                     value="<c:out value='${param.name}'/>"
                     maxlength="50" autocomplete="name" required>
            </div>
          </div>
          <div>
            <label class="fa-label" for="findPwPhone">전화번호 <span>*</span></label>
            <div class="fa-input-wrap">
              <input class="fa-input js-phone" type="tel" id="findPwPhone" name="phone"
                     placeholder="010-0000-0000"
                     value="<c:out value='${param.phone}'/>"
                     maxlength="15" autocomplete="tel" required>
            </div>
          </div>
        </div>

        <div class="fa-field">
          <label class="fa-label" for="findPwEmail">이메일 <span>*</span></label>
          <div class="fa-input-wrap">
            <input class="fa-input" type="email" id="findPwEmail" name="email"
                   placeholder="example@email.com"
                   value="<c:out value='${param.email}'/>"
                   maxlength="100" autocomplete="email" required>
            <span class="fa-input-icon">@</span>
          </div>
        </div>

        <button type="submit" class="fa-submit-btn">▶ 본인 확인</button>
      </form>

      <%-- 본인 확인 완료 후 노출. Controller에서 resetReady=true, resetKey 값을 내려주면 됨. --%>
      <c:if test="${resetReady eq true}">
        <form class="fa-form reset" method="post" action="${ctx}/users/resetPassword.do" data-form-type="reset">
          <input type="hidden" name="resetKey" value="<c:out value='${resetKey}'/>">
          <input type="hidden" name="login_id" id="id_field" value="${verifiedLoginId}">
           <input type="hidden"
             name="is_logged"
             value="0">

          <div class="fa-reset-head">
            <div class="fa-reset-title">새 비밀번호 설정</div>
            <div class="fa-reset-desc">확인된 계정: <strong><c:out value="${verifiedLoginId}" /></strong></div>
          </div>

          <div class="fa-field">
            <label class="fa-label" for="newPasswd">새 비밀번호 <span>*</span></label>
            <div class="fa-input-wrap">
              <input class="fa-input" type="password" id="newPasswd" name="newPasswd"
                     placeholder="영문+숫자+특수문자, 8자 이상"
                     maxlength="50" autocomplete="new-password" required>
              <span class="fa-input-icon">●</span>
            </div>
            <div class="fa-pw-meter">
              <span class="bar"></span><span class="bar"></span><span class="bar"></span><span class="bar"></span>
            </div>
            <div id="pwStrengthMsg" class="fa-help">비밀번호 정책을 만족해야 변경할 수 있습니다.</div>
          </div>

          <div class="fa-field">
            <label class="fa-label" for="newPasswdCheck">새 비밀번호 확인 <span>*</span></label>
            <div class="fa-input-wrap">
              <input class="fa-input" type="password" id="newPasswdCheck" name="newPasswdCheck"
                     placeholder="새 비밀번호를 다시 입력하세요"
                     maxlength="50" autocomplete="new-password" required>
              <span class="fa-input-icon">●</span>
            </div>
            <div id="pwMatchMsg" class="fa-help">위 비밀번호와 동일하게 입력하세요.</div>
          </div>

          <button type="submit" class="fa-submit-btn">▶ 비밀번호 변경</button>
        </form>
      </c:if>
    </section>

    <div class="fa-footer-links">
      <a href="${ctx}/users/loginUserForm.do">로그인</a>
      <span></span>
      <a href="${ctx}/users/registerUserForm.do">회원가입</a>
      <span></span>
      <a href="${ctx}/cs/noticeList.do">고객센터</a>
    </div>
  </main>

  <%-- RIGHT GUIDE --%>
  <aside class="fa-right-panel">
    <div class="fa-right-eyebrow">RECOVERY GUIDE</div>

    <div class="fa-guide-card highlight">
      <div class="fg-num">01</div>
      <div class="fg-body">
        <div class="fg-title">아이디는 일부 마스킹</div>
        <div class="fg-desc">조회 성공 시 전체 아이디가 아니라 예: abc**** 형식으로 안내합니다.</div>
      </div>
    </div>

    <div class="fa-guide-card">
      <div class="fg-num">02</div>
      <div class="fg-body">
        <div class="fg-title">비밀번호는 재설정만 가능</div>
        <div class="fg-desc">보안을 위해 기존 비밀번호는 확인하거나 복호화할 수 없습니다.</div>
      </div>
    </div>
 
    <div class="fa-guide-card">
      <div class="fg-num">03</div>
      <div class="fg-body">
        <div class="fg-title">정보가 기억나지 않는다면</div>
        <div class="fg-desc">고객센터 1:1 문의를 통해 계정 확인 절차를 진행하세요.</div>
      </div>
    </div>

    <div class="fa-policy-box">
      <div class="fp-title">PASSWORD POLICY</div>
      <ul>
        <li>최소 8자 이상</li>
        <li>영문, 숫자, 특수문자 조합</li>
        <li>기존 비밀번호와 동일한 값 사용 불가</li>
        <li>재설정 후 자동 로그인되지 않음</li>
      </ul>
    </div>

    <a class="fa-help-link" href="${ctx}/cs/myInquiryList.do">1:1 문의로 도움받기 →</a>
  </aside>

</div>

<script>
(function() {
  const tabs = document.querySelectorAll('.fa-tab');
  const panels = document.querySelectorAll('.fa-panel');
  const sideSteps = document.querySelectorAll('[data-side-step]');

  function activate(tabName) {
    tabs.forEach(function(tab) {
      tab.classList.toggle('on', tab.dataset.tab === tabName);
    });

    panels.forEach(function(panel) {
      panel.classList.toggle('on', panel.id === tabName + 'Panel');
    });

    sideSteps.forEach(function(step) {
      step.classList.toggle('on', step.dataset.sideStep === tabName);
    });
  }

  tabs.forEach(function(tab) {
    tab.addEventListener('click', function() {
      activate(tab.dataset.tab);
    });
  });

  activate('${tab}');

  document.querySelectorAll('.js-phone').forEach(function(input) {
    input.addEventListener('input', function() {
      let value = input.value.replace(/[^0-9]/g, '').slice(0, 11);

      if (value.length >= 8) {
        value = value.replace(/^(\d{3})(\d{4})(\d{0,4}).*/, '$1-$2-$3');
      } else if (value.length >= 4) {
        value = value.replace(/^(\d{3})(\d{0,4}).*/, '$1-$2');
      }

      input.value = value;
    });
  });

  function validateRequired(form) {
    const requiredInputs = form.querySelectorAll('[required]');
    let valid = true;

    requiredInputs.forEach(function(input) {
      const empty = input.value.trim().length === 0;
      input.classList.toggle('error', empty);
      if (empty) valid = false;
    });

    return valid;
  }

  document.querySelectorAll('.fa-form').forEach(function(form) {
	  form.addEventListener('submit', function(event) {

	    let valid = validateRequired(form);

	    // 비밀번호 검증 추가
	    if (newPw && newPwCheck) {
	      const score = scorePassword(newPw.value);

	      if (score < 4 || newPw.value !== newPwCheck.value) {
	        valid = false;

	        renderStrength();
	        renderMatch();
	      }
	    }

	    if (!valid) {
	      event.preventDefault();

	      const first = form.querySelector('.error');
	      if (first) first.focus();
	    }
	  });
	});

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
    if (!newPw) return;

    const value = newPw.value;
    const score = scorePassword(value);
    meterBars.forEach(function(bar, index) {
      bar.className = 'bar';
      if (index < score) {
        bar.classList.add(score < 3 ? 'weak' : score < 4 ? 'mid' : 'strong');
      }
    });

    if (value.length === 0) {
      strengthMsg.textContent = '비밀번호 정책을 만족해야 변경할 수 있습니다.';
      strengthMsg.className = 'fa-help';
      newPw.classList.remove('error', 'success');
    } else if (score < 4) {
      strengthMsg.textContent = '영문, 숫자, 특수문자를 포함해 8자 이상 입력하세요.';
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
    if (!newPw || !newPwCheck || !matchMsg) return;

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

  if (newPw) newPw.addEventListener('input', renderStrength);
  if (newPwCheck) newPwCheck.addEventListener('input', renderMatch);
})();
</script>

</body>
</html>
