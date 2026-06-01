<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
 
<%--
  ════════════════════════════════════════════════════════════════
   COM-AUTH-SIGNUP · registerUserForm.jsp
   회원가입 페이지
  ════════════════════════════════════════════════════════════════
--%>

<c:set var="pageTitle" value="회원가입" />
<c:set var="activeNav" value="" />
<c:set var="pageCss" value="signup.css?v=15" />

<%-- 공통 헤더를 쓰되 회원가입 전용 body/main 클래스 부여 --%>
<c:set var="bodyClass" value="signup-body" />
<c:set var="mainClass" value="kt-main--signup" />

<%-- 회원가입 페이지에서는 헤더의 회원가입 버튼 숨김 --%>
<c:set var="hideSignupButton" value="${true}" scope="page" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="signup-page">

  <aside class="signup-left-panel">
    <div>
      <div class="signup-left-eyebrow">신규 회원가입</div>
      <div class="signup-left-title">JOIN<br>KICK<span class="inv">-TREFF</span></div>
      <p class="signup-left-desc">지금 가입하고 팀을 찾거나<br>직접 창단하세요.</p>

      <div class="field-index" id="fieldIndex">
        <div class="fi-item active" data-target="name"><div class="fi-num">01</div><span class="fi-name">이름</span><span class="fi-req">필수</span></div>
        <div class="fi-item active" data-target="birth"><div class="fi-num">02</div><span class="fi-name">생년월일</span><span class="fi-req">필수</span></div>
        <div class="fi-item active" data-target="gender"><div class="fi-num">03</div><span class="fi-name">성별</span><span class="fi-req">필수</span></div>
        <div class="fi-item active" data-target="id"><div class="fi-num">04</div><span class="fi-name">아이디</span><span class="fi-req">필수</span></div>
        <div class="fi-item" data-target="nickname"><div class="fi-num">05</div><span class="fi-name">닉네임</span><span class="fi-req">필수</span></div>
        <div class="fi-item" data-target="passwd"><div class="fi-num">06</div><span class="fi-name">비밀번호</span><span class="fi-req">필수</span></div>
        <div class="fi-item" data-target="email"><div class="fi-num">07</div><span class="fi-name">이메일</span><span class="fi-req">필수</span></div>
        <div class="fi-item" data-target="phone"><div class="fi-num">08</div><span class="fi-name">전화번호</span><span class="fi-req">필수</span></div>
        <div class="fi-item" data-target="zipcode"><div class="fi-num">09</div><span class="fi-name">주소</span><span class="fi-req">필수</span></div>
        <div class="fi-item" data-target="mainPosition"><div class="fi-num">10</div><span class="fi-name">포지션</span><span class="fi-req">필수</span></div>
        <div class="fi-item" data-target="terms"><div class="fi-num">11</div><span class="fi-name">약관 동의</span><span class="fi-req">필수</span></div>
      </div>
    </div>
    <div class="signup-left-bottom">
      <p>이미 계정이 있으신가요?&nbsp;&nbsp;<a class="signup-left-link" href="${ctx}/users/loginUserForm.do">로그인 →</a></p>
    </div>
  </aside>

  <main class="signup-right-panel">
    <div class="progress-wrap">
      <div class="progress-top">
        <span class="progress-text">입력 진행률</span>
        <span class="progress-pct" id="progressPct">0%</span>
      </div>
      <div class="progress-bar"><div class="progress-fill" id="progressFill" style="width:0%"></div></div>
    </div>

    <c:if test="${not empty errorMsg}">
      <div class="form-global-error">✕ <c:out value="${errorMsg}" /></div>
    </c:if>

    <form id="register_form" class="signup-form" action="${ctx}/users/registerUser.do" method="post" novalidate>
      <input type="hidden" name="mainPosition" id="mainPosition" value="">
      <input type="hidden" name="subPositions" id="subPositions" value="">

      <div class="sec-header">
        <span class="sec-num">01</span>
        <span class="sec-title">기본 정보</span>
        <span class="sec-badge">BASIC INFO</span>
      </div>

      <div class="form-row" id="row-name">
        <div class="row-label-wrap">
          <div class="row-label">이름 <span class="row-req">필수</span></div>
          <div class="row-label-desc">실명을 입력하세요<br>가입 후 변경 제한</div>
        </div>
        <div class="row-input-wrap">
          <input class="f-input input-check" type="text" id="name" name="name" maxlength="50" placeholder="홍길동" required>
          <div class="f-feedback f-hint" id="msg_name">본인 확인에 사용됩니다.</div>
        </div>
      </div>

      <div class="form-row" id="row-birth">
        <div class="row-label-wrap">
          <div class="row-label">생년월일 <span class="row-req">필수</span></div>
          <div class="row-label-desc">YYYY / MM / DD</div>
        </div>
        <div class="row-input-wrap">
          <div class="birth-row">
            <select class="f-select input-check" id="year" name="year" required>
              <option value="">년도</option>
              <% for (int y = 2012; y >= 1950; y--) { %>
                <option value="<%= y %>"><%= y %></option>
              <% } %>
            </select>
            <select class="f-select input-check" id="month" name="month" required>
              <option value="">월</option>
              <% for (int m = 1; m <= 12; m++) { String v = String.format("%02d", m); %>
                <option value="<%= v %>"><%= v %></option>
              <% } %>
            </select>
            <select class="f-select input-check" id="day" name="day" required>
              <option value="">일</option>
              <% for (int d = 1; d <= 31; d++) { String v = String.format("%02d", d); %>
                <option value="<%= v %>"><%= v %></option>
              <% } %>
            </select>
          </div>
          <div class="f-feedback f-hint" id="msg_birth">만 14세 미만은 가입이 제한됩니다.</div>
        </div>
      </div>

      <div class="form-row" id="row-gender">
        <div class="row-label-wrap">
          <div class="row-label">성별 <span class="row-req">필수</span></div>
        </div>
        <div class="row-input-wrap">
          <input type="hidden" name="gender" id="gender" value="">
          <div class="gender-row">
            <button type="button" class="gender-btn" data-gender="1">남성</button>
            <button type="button" class="gender-btn" data-gender="2">여성</button>
          </div>
          <div class="f-feedback f-hint" id="msg_gender">성별을 선택하세요.</div>
        </div>
      </div>

      <div class="form-row active-row" id="row-id">
        <div class="row-label-wrap">
          <div class="row-label">아이디 <span class="row-req">필수</span></div>
          <div class="row-label-desc">영문·숫자 허용<br>4~20자 · 수정 불가</div>
        </div>
        <div class="row-input-wrap">
          <div class="input-btn-row">
            <input class="f-input input-check" type="text" id="id" name="id" maxlength="20" placeholder="kick_player99" autocomplete="off" required>
            <button type="button" class="action-btn" id="id_check">중복 확인</button>
          </div>
          <div class="f-feedback f-hint" id="msg_id">아이디 중복 확인이 필요합니다.</div>
        </div>
      </div>

      <div class="form-row" id="row-nickname">
        <div class="row-label-wrap">
          <div class="row-label">닉네임 <span class="row-req">필수</span></div>
          <div class="row-label-desc">2~20자<br>한글·영문·숫자 허용</div>
        </div>
        <div class="row-input-wrap">
          <div class="input-btn-row">
            <input class="f-input input-check" type="text" id="nickname" name="nickname" maxlength="30" placeholder="축구왕" autocomplete="off" required>
            <button type="button" class="action-btn" id="nickname_check">중복 확인</button>
          </div>
          <div class="f-feedback f-hint" id="msg_nickname">닉네임 중복 확인이 필요합니다.</div>
        </div>
      </div>

      <div class="form-row" id="row-passwd">
        <div class="row-label-wrap">
          <div class="row-label">비밀번호 <span class="row-req">필수</span></div>
          <div class="row-label-desc">최소 8자<br>영문+숫자+특수문자</div>
        </div>
        <div class="row-input-wrap">
          <input class="f-input input-check" type="password" id="passwd" name="passwd" maxlength="50" placeholder="비밀번호 입력" required>
          <div class="pw-strength-wrap">
            <div class="pw-bars"><div class="pw-bar" id="pwBar1"></div><div class="pw-bar" id="pwBar2"></div><div class="pw-bar" id="pwBar3"></div><div class="pw-bar" id="pwBar4"></div></div>
            <div class="pw-label" id="pwLabel">비밀번호를 입력하세요</div>
          </div>
        </div>
      </div>

      <div class="form-row" id="row-passwd2">
        <div class="row-label-wrap">
          <div class="row-label">비밀번호 확인 <span class="row-req">필수</span></div>
        </div>
        <div class="row-input-wrap">
          <input class="f-input input-check" type="password" id="passwd2" name="passwd2" maxlength="50" placeholder="비밀번호 재입력" required>
          <div class="f-feedback f-hint" id="msg_passwd2">위 비밀번호와 동일하게 입력하세요.</div>
        </div>
      </div>

      <div class="sec-header">
        <span class="sec-num">02</span>
        <span class="sec-title">연락처</span>
        <span class="sec-badge">CONTACT</span>
      </div>

      <div class="form-row" id="row-email">
        <div class="row-label-wrap">
          <div class="row-label">이메일 <span class="row-req">필수</span></div>
          <div class="row-label-desc">비밀번호 찾기에 사용</div>
        </div>
        <div class="row-input-wrap">
          <div class="input-btn-row">
            <input class="f-input input-check" type="email" id="email" name="email" maxlength="100" placeholder="example@email.com" autocomplete="off" required>
            <button type="button" class="action-btn" id="email_check">중복 확인</button>
          </div>
          <div class="f-feedback f-hint" id="msg_email">이메일 중복 확인이 필요합니다.</div>
        </div>
      </div>

      <div class="form-row" id="row-phone">
        <div class="row-label-wrap">
          <div class="row-label">전화번호 <span class="row-req">필수</span></div>
          <div class="row-label-desc">숫자만 입력 가능<br>자동 형식 적용</div>
        </div>
        <div class="row-input-wrap">
          <input class="f-input input-check" type="tel" id="phone" name="phone" maxlength="15" placeholder="010-0000-0000" required>
          <div class="f-feedback f-hint" id="msg_phone">ID/PW 찾기 본인 확인에 사용됩니다.</div>
        </div>
      </div>

      <div class="sec-header">
        <span class="sec-num">03</span>
        <span class="sec-title">주소</span>
        <span class="sec-badge">ADDRESS</span>
      </div>

      <div class="form-row" id="row-zipcode">
        <div class="row-label-wrap">
          <div class="row-label">우편번호 <span class="row-req">필수</span></div>
          <div class="row-label-desc">경기 매칭 지역 필터에 활용</div>
        </div>
        <div class="row-input-wrap">
          <div class="addr-search-row">
            <input class="f-input input-check" type="text" id="zipcode" name="zipcode" maxlength="5" placeholder="우편번호" required>
            <button type="button" class="action-btn" id="findZipBtn">🔍 주소 찾기</button>
          </div>
          <div class="f-feedback f-hint" id="msg_zipcode">숫자 5자리 우편번호를 입력하세요.</div>
        </div>
      </div>

      <div class="form-row" id="row-address1">
        <div class="row-label-wrap">
          <div class="row-label">기본 주소 <span class="row-req">필수</span></div>
        </div>
        <div class="row-input-wrap">
          <input class="f-input input-check" type="text" id="address1" name="address1" maxlength="200" placeholder="기본 주소" required>
          <div class="f-feedback f-hint" id="msg_address1">주소 찾기 또는 직접 입력이 가능합니다.</div>
        </div>
      </div>

      <div class="form-row" id="row-address2">
        <div class="row-label-wrap">
          <div class="row-label">상세 주소 <span class="row-req">필수</span></div>
        </div>
        <div class="row-input-wrap">
          <input class="f-input input-check" type="text" id="address2" name="address2" maxlength="400" placeholder="상세 주소 입력" required>
          <div class="f-feedback f-hint" id="msg_address2">동·호수 등 상세 주소를 입력하세요.</div>
        </div>
      </div>

      <div class="sec-header">
        <span class="sec-num">04</span>
        <span class="sec-title">포지션</span>
        <span class="sec-badge">POSITION</span>
      </div>

      <div class="form-row" id="row-mainPosition">
        <div class="row-label-wrap">
          <div class="row-label">주 포지션 <span class="row-req">1개 필수</span></div>
          <div class="row-label-desc">프로필 메인 표시</div>
        </div>
        <div class="row-input-wrap">
          <div class="pos-pills-row" id="mainPosGroup">
            <button type="button" class="pos-pill" data-pos="1"><span class="p-code">GK</span><span class="p-name">골키퍼</span></button>
            <button type="button" class="pos-pill" data-pos="2"><span class="p-code">DF</span><span class="p-name">수비수</span></button>
            <button type="button" class="pos-pill" data-pos="3"><span class="p-code">MF</span><span class="p-name">미드필더</span></button>
            <button type="button" class="pos-pill" data-pos="4"><span class="p-code">FW</span><span class="p-name">공격수</span></button>
          </div>
          <div class="f-feedback f-hint" id="msg_mainPosition">주 포지션을 1개 선택하세요.</div>
        </div>
      </div>

      <div class="form-row" id="row-subPositions">
        <div class="row-label-wrap">
          <div class="row-label">부 포지션 <span class="row-opt">최대 3개</span></div>
          <div class="row-label-desc">주 포지션과 중복 불가</div>
        </div>
        <div class="row-input-wrap">
          <div class="pos-pills-row" id="subPosGroup">
            <button type="button" class="pos-pill" data-pos="1"><span class="p-code">GK</span><span class="p-name">골키퍼</span></button>
            <button type="button" class="pos-pill" data-pos="2"><span class="p-code">DF</span><span class="p-name">수비수</span></button>
            <button type="button" class="pos-pill" data-pos="3"><span class="p-code">MF</span><span class="p-name">미드필더</span></button>
            <button type="button" class="pos-pill" data-pos="4"><span class="p-code">FW</span><span class="p-name">공격수</span></button>
          </div>
          <div class="pos-tip" id="msg_subPositions">부 포지션은 선택 사항입니다. 최대 3개까지 선택할 수 있습니다.</div>
        </div>
      </div>

      <div class="sec-header">
        <span class="sec-num">05</span>
        <span class="sec-title">약관 동의</span>
        <span class="sec-badge">TERMS</span>
      </div>

      <div class="agree-wrap" id="row-terms">
        <label class="agree-all" for="agreeAll">
          <input class="agree-check" type="checkbox" id="agreeAll">
          <span class="chk-box"><span class="chk-icon">✓</span></span>
          <span class="agree-all-label">전체 동의</span>
          <span class="agree-sub">필수 · 선택 항목 포함</span>
        </label>
		<div class="agree-list">
		
		  <div class="agree-item">
		    <label class="agree-check-label" for="agreeService">
		      <input class="agree-check required-agree" type="checkbox"
		             id="agreeService" name="agreeService" value="Y">
		      <span class="chk-box"><span class="chk-icon">✓</span></span>
		      <span class="agree-text">서비스 이용약관에 동의합니다</span>
		      <span class="a-req">필수</span>
		    </label>
		
		    <button type="button"
		            class="terms-open-btn"
		            data-terms="service"
		            aria-label="서비스 이용약관 보기">
		      <span class="a-arrow">→</span>
		    </button>
		  </div>
		
		  <div class="agree-item">
		    <label class="agree-check-label" for="agreePrivacy">
		      <input class="agree-check required-agree" type="checkbox"
		             id="agreePrivacy" name="agreePrivacy" value="Y">
		      <span class="chk-box"><span class="chk-icon">✓</span></span>
		      <span class="agree-text">개인정보 수집 및 이용에 동의합니다</span>
		      <span class="a-req">필수</span>
		    </label>
		
		    <button type="button"
		            class="terms-open-btn"
		            data-terms="privacy"
		            aria-label="개인정보 수집 및 이용 약관 보기">
		      <span class="a-arrow">→</span>
		    </button>
		  </div>
		
		  <div class="agree-item">
		    <label class="agree-check-label" for="agreeMarketing">
		      <input class="agree-check" type="checkbox"
		             id="agreeMarketing" name="agreeMarketing" value="Y">
		      <span class="chk-box"><span class="chk-icon">✓</span></span>
		      <span class="agree-text">마케팅 및 이벤트 알림 수신에 동의합니다</span>
		      <span class="a-opt">선택</span>
		    </label>
		
		    <button type="button"
		            class="terms-open-btn"
		            data-terms="marketing"
		            aria-label="마케팅 및 이벤트 알림 약관 보기">
		      <span class="a-arrow">→</span>
		    </button>
		  </div>
		
		</div>
      </div>
      <div class="f-feedback f-hint" id="msg_terms">필수 약관 2개에 동의해야 가입이 가능합니다.</div>

      <div class="submit-section">
        <div class="submit-row">
          <a class="btn-back" href="${ctx}/main/main.do">← 이전</a>
          <button type="submit" class="btn-submit">▶ &nbsp;회원가입 완료</button>
        </div>
        <div class="submit-note">
          <span class="lime">*</span> 필수 항목을 모두 입력해야 가입이 완료됩니다.&nbsp;&nbsp;·&nbsp;&nbsp;
          티어는 팀간 매치 5경기 완료 후 자동 산정됩니다.
        </div>
      </div>
    </form>
		<%-- 약관 상세 모달 --%>
		    <div class="terms-modal" id="termsModal" aria-hidden="true">
		      <div class="terms-modal-backdrop" data-terms-close></div>
		
		      <section class="terms-modal-card"
		               role="dialog"
		               aria-modal="true"
		               aria-labelledby="termsModalTitle"
		               tabindex="-1">
		
		        <div class="terms-modal-head">
		          <div>
		            <div class="terms-modal-eyebrow" id="termsModalBadge">TERMS</div>
		            <h2 class="terms-modal-title" id="termsModalTitle">약관 상세</h2>
		          </div>
		
		          <button type="button"
		                  class="terms-modal-close"
		                  data-terms-close
		                  aria-label="약관 모달 닫기">
		            ×
		          </button>
		        </div>
		
		        <div class="terms-modal-body" id="termsModalBody"></div>
		
		        <div class="terms-modal-foot">
		          <button type="button" class="terms-modal-confirm" data-terms-close>
		            확인했습니다
		          </button>
		        </div>
		      </section>
		    </div>    
  </main>
</div>

<script>
(function() {
  const ctx = '${ctx}';
  const form = document.getElementById('register_form');

  const state = {
    idChecked: false,
    checkedId: '',
    nicknameChecked: false,
    checkedNickname: '',
    emailChecked: false,
    checkedEmail: '',
    mainPosition: '',
    subPositions: []
  };

  function $(id) { return document.getElementById(id); }

  function setFeedback(id, message, type) {
    const el = $('msg_' + id);
    if (!el) return;
    el.textContent = message;
    el.className = 'f-feedback ' + (type === 'ok' ? 'f-ok' : type === 'err' ? 'f-err' : type === 'warn' ? 'f-warn' : 'f-hint');
  }

  function setInputState(input, type) {
    if (!input) return;
    input.classList.remove('ok', 'error');
    if (type === 'ok') input.classList.add('ok');
    if (type === 'err') input.classList.add('error');
  }

  function validId(value) { return /^[A-Za-z0-9_]{4,20}$/.test(value); }
  function validNickname(value) { return /^[가-힣A-Za-z0-9]{2,20}$/.test(value); }
  function validEmail(value) { return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(value); }
  function validPhone(value) { return /^010-?\d{4}-?\d{4}$/.test(value); }
  function validPassword(value) { return /^(?=.*[A-Za-z])(?=.*\d)(?=.*[^A-Za-z0-9]).{8,50}$/.test(value); }

  function postCheck(url, data) {
    return fetch(url, {
      method: 'POST',
      headers: {'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8'},
      body: new URLSearchParams(data).toString()
    }).then(function(response) {
      if (!response.ok) throw new Error('network');
      return response.json();
    });
  }

  function bindDuplicateCheck(buttonId, inputId, url, paramName, validator, okText, duplicatedText, stateKey, checkedKey) {
    const btn = $(buttonId);
    const input = $(inputId);
    if (!btn || !input) return;

    input.addEventListener('input', function() {
      state[stateKey] = false;
      state[checkedKey] = '';
      btn.classList.remove('done', 'active');
      btn.textContent = '중복 확인';
      setInputState(input, '');
      setFeedback(inputId, '중복 확인이 필요합니다.', 'hint');
      updateProgress();
    });

    btn.addEventListener('click', function() {
      const value = input.value.trim();
      const validateMsg = validator(value);
      if (validateMsg) {
        state[stateKey] = false;
        state[checkedKey] = '';
        setInputState(input, 'err');
        setFeedback(inputId, validateMsg, 'err');
        input.focus();
        updateProgress();
        return;
      }

      btn.disabled = true;
      btn.textContent = '확인중...';

      const data = {};
      data[paramName] = value;

      postCheck(url, data).then(function(param) {
        if (param.result === 'notFound') {
          state[stateKey] = true;
          state[checkedKey] = value;
          setInputState(input, 'ok');
          btn.classList.add('done', 'active');
          btn.textContent = '확인 완료';
          setFeedback(inputId, okText, 'ok');
        } else if (param.result === 'duplicated') {
          state[stateKey] = false;
          state[checkedKey] = '';
          setInputState(input, 'err');
          btn.classList.remove('done', 'active');
          btn.textContent = '중복 확인';
          setFeedback(inputId, duplicatedText, 'err');
          input.focus();
        } else {
          state[stateKey] = false;
          state[checkedKey] = '';
          setInputState(input, 'err');
          setFeedback(inputId, '중복 확인 중 오류가 발생했습니다.', 'err');
        }
      }).catch(function() {
        state[stateKey] = false;
        state[checkedKey] = '';
        setInputState(input, 'err');
        setFeedback(inputId, '네트워크 오류가 발생했습니다.', 'err');
      }).finally(function() {
        btn.disabled = false;
        if (!state[stateKey]) btn.textContent = '중복 확인';
        updateProgress();
      });
    });
  }

  bindDuplicateCheck(
    'id_check', 'id', ctx + '/users/checkId.do', 'id',
    function(value) {
      if (value.length === 0) return '아이디를 입력하세요.';
      if (!validId(value)) return '아이디는 영문, 숫자, _ 조합 4~20자입니다.';
      return null;
    },
    '✓ 사용 가능한 아이디입니다.',
    '✕ 이미 사용 중인 아이디입니다.',
    'idChecked', 'checkedId'
  );

  bindDuplicateCheck(
    'nickname_check', 'nickname', ctx + '/users/checkNickname.do', 'nickname',
    function(value) {
      if (value.length === 0) return '닉네임을 입력하세요.';
      if (!validNickname(value)) return '닉네임은 한글, 영문, 숫자 2~20자입니다.';
      return null;
    },
    '✓ 사용 가능한 닉네임입니다.',
    '✕ 이미 사용 중인 닉네임입니다.',
    'nicknameChecked', 'checkedNickname'
  );

  bindDuplicateCheck(
    'email_check', 'email', ctx + '/users/checkEmail.do', 'email',
    function(value) {
      if (value.length === 0) return '이메일을 입력하세요.';
      if (!validEmail(value)) return '이메일 형식이 올바르지 않습니다.';
      return null;
    },
    '✓ 사용 가능한 이메일입니다.',
    '✕ 해당 이메일로 등록된 계정이 이미 존재합니다.',
    'emailChecked', 'checkedEmail'
  );

  document.querySelectorAll('.gender-btn').forEach(function(btn) {
    btn.addEventListener('click', function() {
      const gender = btn.dataset.gender;
      $('gender').value = gender;
      document.querySelectorAll('.gender-btn').forEach(function(b) {
        b.classList.remove('selected-m', 'selected-f', 'selected-n');
      });
      btn.classList.add(gender === '1' ? 'selected-m' : 'selected-f');
      setFeedback('gender', '✓ 성별이 선택되었습니다.', 'ok');
      updateProgress();
    });
  });

  function updatePasswordStrength() {
    const pw = $('passwd').value;
    const bars = [$('pwBar1'), $('pwBar2'), $('pwBar3'), $('pwBar4')];
    bars.forEach(function(bar) { bar.className = 'pw-bar'; });
    const label = $('pwLabel');

    let score = 0;
    if (pw.length >= 8) score++;
    if (/[A-Za-z]/.test(pw)) score++;
    if (/\d/.test(pw)) score++;
    if (/[^A-Za-z0-9]/.test(pw)) score++;

    if (pw.length === 0) {
      label.className = 'pw-label';
      label.textContent = '비밀번호를 입력하세요';
      setInputState($('passwd'), '');
      return;
    }

    const cls = score <= 2 ? 'w' : score === 3 ? 'm' : 's';
    for (let i = 0; i < score; i++) bars[i].classList.add(cls);
    label.className = 'pw-label ' + cls;

    if (score <= 2) label.textContent = '약함 — 영문, 숫자, 특수문자를 조합하세요';
    else if (score === 3) label.textContent = '보통 — 한 가지 조건을 더 추가하세요';
    else label.textContent = '강력 — 사용 가능한 비밀번호입니다';

    setInputState($('passwd'), validPassword(pw) ? 'ok' : 'err');
  }

  $('passwd').addEventListener('input', function() {
    updatePasswordStrength();
    checkPasswordConfirm();
    updateProgress();
  });
  $('passwd2').addEventListener('input', function() {
    checkPasswordConfirm();
    updateProgress();
  });

  function checkPasswordConfirm() {
    const pw = $('passwd').value;
    const pw2 = $('passwd2').value;
    if (pw2.length === 0) {
      setInputState($('passwd2'), '');
      setFeedback('passwd2', '위 비밀번호와 동일하게 입력하세요.', 'hint');
      return false;
    }
    if (pw === pw2) {
      setInputState($('passwd2'), 'ok');
      setFeedback('passwd2', '✓ 비밀번호가 일치합니다.', 'ok');
      return true;
    }
    setInputState($('passwd2'), 'err');
    setFeedback('passwd2', '✕ 비밀번호가 일치하지 않습니다.', 'err');
    return false;
  }

  $('phone').addEventListener('input', function() {
    let v = this.value.replace(/[^0-9]/g, '').slice(0, 11);
    if (v.length > 7) v = v.replace(/(\d{3})(\d{4})(\d{0,4})/, '$1-$2-$3');
    else if (v.length > 3) v = v.replace(/(\d{3})(\d{0,4})/, '$1-$2');
    this.value = v;
    setInputState(this, validPhone(v) ? 'ok' : '');
    updateProgress();
  });

  /* =========================================================
  REQUIRED FIELD LIVE FEEDBACK
  회원가입 완료 클릭 후 뜬 빨간 오류 문구를 입력 즉시 정상화
========================================================= */

function bindRequiredTextLive(id, okText, hintText) {
 const input = $(id);
 if (!input) return;

 function run() {
   const value = input.value.trim();

   if (value.length > 0) {
     setInputState(input, 'ok');
     setFeedback(id, okText, 'ok');
   } else {
     setInputState(input, '');
     setFeedback(id, hintText, 'hint');
   }

   updateProgress();
 }

 input.addEventListener('input', run);
 input.addEventListener('change', run);
}

function validateBirthLive() {
 const year = $('year').value;
 const month = $('month').value;
 const day = $('day').value;

 if (year && month && day) {
   setFeedback('birth', '✓ 생년월일이 선택되었습니다.', 'ok');
 } else if (year || month || day) {
   setFeedback('birth', '생년월일을 모두 선택하세요.', 'warn');
 } else {
   setFeedback('birth', '만 14세 미만은 가입이 제한됩니다.', 'hint');
 }

 updateProgress();
}

function validatePhoneLive() {
 const input = $('phone');
 const value = input.value.trim();

 if (value.length === 0) {
   setInputState(input, '');
   setFeedback('phone', 'ID/PW 찾기 본인 확인에 사용됩니다.', 'hint');
 } else if (validPhone(value)) {
   setInputState(input, 'ok');
   setFeedback('phone', '✓ 전화번호가 입력되었습니다.', 'ok');
 } else {
   setInputState(input, 'err');
   setFeedback('phone', '전화번호 형식이 올바르지 않습니다. 예: 010-1234-5678', 'warn');
 }

 updateProgress();
}

function validateZipcodeLive() {
 const input = $('zipcode');
 const value = input.value.trim();

 if (value.length === 0) {
   setInputState(input, '');
   setFeedback('zipcode', '숫자 5자리 우편번호를 입력하세요.', 'hint');
 } else if (/^[0-9]{5}$/.test(value)) {
   setInputState(input, 'ok');
   setFeedback('zipcode', '✓ 우편번호가 입력되었습니다.', 'ok');
 } else {
   setInputState(input, 'err');
   setFeedback('zipcode', '우편번호는 숫자 5자리입니다.', 'warn');
 }

 updateProgress();
}

/* 일반 필수 입력값 */
bindRequiredTextLive(
 'name',
 '✓ 이름이 입력되었습니다.',
 '본인 확인에 사용됩니다.'
);

bindRequiredTextLive(
 'address1',
 '✓ 기본 주소가 입력되었습니다.',
 '주소 찾기 또는 직접 입력이 가능합니다.'
);

bindRequiredTextLive(
 'address2',
 '✓ 상세 주소가 입력되었습니다.',
 '동·호수 등 상세 주소를 입력하세요.'
);

/* 생년월일 */
['year', 'month', 'day'].forEach(function(id) {
 const el = $(id);
 if (!el) return;

 el.addEventListener('change', validateBirthLive);
 el.addEventListener('input', validateBirthLive);
});

/* 전화번호 */
$('phone').addEventListener('input', validatePhoneLive);
$('phone').addEventListener('change', validatePhoneLive);

/* 우편번호 */
$('zipcode').addEventListener('input', validateZipcodeLive);
$('zipcode').addEventListener('change', validateZipcodeLive);
  
  $('findZipBtn').addEventListener('click', function() {
	  execDaumPostcode();
  });

  document.querySelectorAll('#mainPosGroup .pos-pill').forEach(function(btn) {
    btn.addEventListener('click', function() {
      state.mainPosition = btn.dataset.pos;
      $('mainPosition').value = state.mainPosition;
      document.querySelectorAll('#mainPosGroup .pos-pill').forEach(function(b) { b.classList.remove('selected-pri'); });
      btn.classList.add('selected-pri');
      setFeedback('mainPosition', '✓ 주 포지션이 선택되었습니다.', 'ok');
      syncSubPositionDisabled();
      updateProgress();
    });
  });

  document.querySelectorAll('#subPosGroup .pos-pill').forEach(function(btn) {
    btn.addEventListener('click', function() {
      const pos = btn.dataset.pos;
      if (pos === state.mainPosition) return;
      const exists = state.subPositions.indexOf(pos) >= 0;
      if (exists) {
        state.subPositions = state.subPositions.filter(function(p) { return p !== pos; });
        btn.classList.remove('selected-sec');
      } else {
        if (state.subPositions.length >= 3) {
          $('msg_subPositions').textContent = '부 포지션은 최대 3개까지 선택할 수 있습니다.';
          return;
        }
        state.subPositions.push(pos);
        btn.classList.add('selected-sec');
      }
      $('subPositions').value = state.subPositions.join(',');
      updateProgress();
    });
  });

  function syncSubPositionDisabled() {
    state.subPositions = state.subPositions.filter(function(p) { return p !== state.mainPosition; });
    $('subPositions').value = state.subPositions.join(',');
    document.querySelectorAll('#subPosGroup .pos-pill').forEach(function(btn) {
      btn.classList.toggle('disabled', btn.dataset.pos === state.mainPosition);
      if (btn.dataset.pos === state.mainPosition) btn.classList.remove('selected-sec');
    });
  }

  const agreeAll = $('agreeAll');
  agreeAll.addEventListener('change', function() {
    document.querySelectorAll('.agree-check').forEach(function(chk) {
      if (chk !== agreeAll) chk.checked = agreeAll.checked;
    });
    updateTermsMessage();
    updateProgress();
  });
  document.querySelectorAll('.agree-check').forEach(function(chk) {
    if (chk === agreeAll) return;
    chk.addEventListener('change', function() {
      const all = Array.from(document.querySelectorAll('.agree-check')).filter(function(c) { return c !== agreeAll; });
      agreeAll.checked = all.every(function(c) { return c.checked; });
      updateTermsMessage();
      updateProgress();
    });
  });

  function requiredTermsOk() {
    return Array.from(document.querySelectorAll('.required-agree')).every(function(chk) { return chk.checked; });
  }
  function updateTermsMessage() {
    if (requiredTermsOk()) {
      $('msg_terms').textContent = '✓ 필수 약관 동의가 완료되었습니다.';
      $('msg_terms').className = 'f-feedback f-ok';
    } else {
      $('msg_terms').textContent = '필수 약관 2개에 동의해야 가입이 가능합니다.';
      $('msg_terms').className = 'f-feedback f-hint';
    }
  }

  function isFilled(id) {
    const el = $(id);
    return el && el.value && el.value.trim().length > 0;
  }

  function updateProgress() {
    const checks = [
      isFilled('name'),
      isFilled('year') && isFilled('month') && isFilled('day'),
      isFilled('gender'),
      state.idChecked && state.checkedId === $('id').value.trim(),
      state.nicknameChecked && state.checkedNickname === $('nickname').value.trim(),
      validPassword($('passwd').value) && $('passwd').value === $('passwd2').value,
      state.emailChecked && state.checkedEmail === $('email').value.trim(),
      validPhone($('phone').value),
      /^[0-9]{5}$/.test($('zipcode').value.trim()) && isFilled('address1') && isFilled('address2'),
      isFilled('mainPosition'),
      requiredTermsOk()
    ];
    const done = checks.filter(Boolean).length;
    const pct = Math.round(done / checks.length * 100);
    $('progressPct').textContent = pct + '%';
    $('progressFill').style.width = pct + '%';

    document.querySelectorAll('.fi-item').forEach(function(item, idx) {
      item.classList.toggle('done', checks[idx]);
      item.classList.toggle('active', !checks[idx] && idx <= done);
      const num = item.querySelector('.fi-num');
      if (checks[idx]) num.textContent = '✓';
      else num.textContent = String(idx + 1).padStart(2, '0');
    });
  }

  document.querySelectorAll('.input-check, .f-select').forEach(function(el) {
    el.addEventListener('input', updateProgress);
    el.addEventListener('change', updateProgress);
  });

  form.addEventListener('submit', function(event) {
    let valid = true;

    function fail(id, message) {
      setFeedback(id, message, 'err');
      const input = $(id);
      if (input) setInputState(input, 'err');
      if (valid && input) input.focus();
      valid = false;
    }

    if (!isFilled('name')) fail('name', '이름을 입력하세요.');
    if (!isFilled('year') || !isFilled('month') || !isFilled('day')) fail('birth', '생년월일을 모두 선택하세요.');
    if (!isFilled('gender')) fail('gender', '성별을 선택하세요.');
    if (!state.idChecked || state.checkedId !== $('id').value.trim()) fail('id', '아이디 중복 확인을 완료하세요.');
    if (!state.nicknameChecked || state.checkedNickname !== $('nickname').value.trim()) fail('nickname', '닉네임 중복 확인을 완료하세요.');
    if (!validPassword($('passwd').value)) fail('passwd', '비밀번호는 최소 8자, 영문+숫자+특수문자 조합이어야 합니다.');
    if ($('passwd').value !== $('passwd2').value) fail('passwd2', '비밀번호가 일치하지 않습니다.');
    if (!state.emailChecked || state.checkedEmail !== $('email').value.trim()) fail('email', '이메일 중복 확인을 완료하세요.');
    if (!validPhone($('phone').value)) fail('phone', '전화번호 형식이 올바르지 않습니다. 예: 010-1234-5678');
    if (!/^[0-9]{5}$/.test($('zipcode').value.trim())) fail('zipcode', '우편번호는 숫자 5자리입니다.');
    if (!isFilled('address1')) fail('address1', '기본 주소를 입력하세요.');
    if (!isFilled('address2')) fail('address2', '상세 주소를 입력하세요.');
    if (!isFilled('mainPosition')) fail('mainPosition', '주 포지션을 선택하세요.');
    if (!requiredTermsOk()) {
      $('msg_terms').textContent = '필수 약관에 동의해야 가입할 수 있습니다.';
      $('msg_terms').className = 'f-feedback f-err';
      valid = false;
    }

    $('subPositions').value = state.subPositions.join(',');

    if (!valid) {
      event.preventDefault();
      updateProgress();
    }
    
    if (valid) {
        alert('회원가입이 완료되었습니다.');
    }
  });

  updateProgress();
})();
</script>

<script>
/* =========================================================
   회원가입 약관 상세 모달
   - 화살표 버튼 클릭 시 약관 내용 표시
   - 체크박스 동작과 분리
========================================================= */
(function() {
  const modal = document.getElementById('termsModal');
  const modalCard = modal ? modal.querySelector('.terms-modal-card') : null;
  const modalTitle = document.getElementById('termsModalTitle');
  const modalBadge = document.getElementById('termsModalBadge');
  const modalBody = document.getElementById('termsModalBody');

  if (!modal || !modalCard || !modalTitle || !modalBadge || !modalBody) {
    return;
  }

  let lastFocusedButton = null;

  const termsData = {
    service: {
      badge: 'REQUIRED · SERVICE',
      title: '서비스 이용약관',
      sections: [
        {
          heading: '1. 목적',
          items: [
            '본 약관은 KICK-TREFF가 제공하는 아마추어 축구·풋살 매칭 및 팀 관리 서비스의 이용 조건과 절차를 정합니다.',
            '회원은 본 서비스를 통해 팀 생성, 팀 가입 신청, 매치 조회, 매치 신청, 게시판, 채팅, 랭킹 등의 기능을 이용할 수 있습니다.'
          ]
        },
        {
          heading: '2. 회원의 의무',
          items: [
            '회원은 가입 시 정확한 정보를 입력해야 하며, 타인의 정보를 도용해서는 안 됩니다.',
            '회원은 경기 매칭, 게시글, 댓글, 채팅 이용 시 욕설, 비방, 허위 정보, 스팸성 행위를 해서는 안 됩니다.',
            '매치 신청 및 팀 가입 신청 후에는 상대 팀과 팀원에게 피해가 가지 않도록 성실하게 서비스를 이용해야 합니다.'
          ]
        },
        {
          heading: '3. 서비스 이용 제한',
          items: [
            '운영자는 허위 정보 입력, 부정 이용, 반복적인 노쇼, 비매너 행위, 신고 누적 등 서비스 운영에 피해를 주는 행위에 대해 이용을 제한할 수 있습니다.',
            '회원 탈퇴 또는 제재 시에도 경기 기록, 게시글 등 서비스 운영상 필요한 데이터는 관련 정책에 따라 보존될 수 있습니다.'
          ]
        }
      ]
    },

    privacy: {
      badge: 'REQUIRED · PRIVACY',
      title: '개인정보 수집 및 이용',
      sections: [
        {
          heading: '1. 수집 항목',
          items: [
            '필수 항목: 이름, 아이디, 비밀번호, 닉네임, 이메일, 전화번호, 생년월일, 성별, 주소, 주 포지션',
            '선택 또는 서비스 이용 중 생성 항목: 부 포지션, 프로필 이미지, 소속 팀, 경기 기록, 게시글, 댓글, 문의 및 신고 내역'
          ]
        },
        {
          heading: '2. 이용 목적',
          items: [
            '회원 식별, 로그인, 아이디·비밀번호 찾기, 회원 관리에 사용합니다.',
            '팀 가입, 매치 신청, 경기 기록, 랭킹 산정, 알림, 고객 문의 및 신고 처리에 사용합니다.',
            '서비스 부정 이용 방지와 안전한 커뮤니티 운영을 위해 사용합니다.'
          ]
        },
        {
          heading: '3. 보관 및 동의 거부',
          items: [
            '회원 탈퇴 시 개인정보는 정책에 따라 삭제 또는 마스킹 처리될 수 있으며, 경기 기록처럼 서비스 운영에 필요한 정보는 비식별 형태로 보존될 수 있습니다.',
            '개인정보 수집 및 이용에 동의하지 않을 수 있으나, 필수 항목 동의 거부 시 회원가입이 제한됩니다.'
          ]
        }
      ]
    },

    marketing: {
      badge: 'OPTIONAL · MARKETING',
      title: '마케팅 및 이벤트 알림 수신',
      sections: [
        {
          heading: '1. 수신 내용',
          items: [
            'KICK-TREFF의 이벤트, 신규 기능, 서비스 안내, 매칭 관련 프로모션 정보를 받을 수 있습니다.',
            '알림은 서비스 내 알림, 이메일 등 프로젝트에서 제공하는 방식으로 발송될 수 있습니다.'
          ]
        },
        {
          heading: '2. 선택 동의',
          items: [
            '마케팅 및 이벤트 알림 수신 동의는 선택 항목입니다.',
            '동의하지 않아도 회원가입과 기본 서비스 이용에는 제한이 없습니다.'
          ]
        }
      ]
    }
  };

  function renderTerms(data) {
    modalBadge.textContent = data.badge;
    modalTitle.textContent = data.title;
    modalBody.innerHTML = '';

    data.sections.forEach(function(section) {
      const sectionEl = document.createElement('div');
      sectionEl.className = 'terms-modal-section';

      const headingEl = document.createElement('h3');
      headingEl.textContent = section.heading;
      sectionEl.appendChild(headingEl);

      const listEl = document.createElement('ul');

      section.items.forEach(function(item) {
        const itemEl = document.createElement('li');
        itemEl.textContent = item;
        listEl.appendChild(itemEl);
      });

      sectionEl.appendChild(listEl);
      modalBody.appendChild(sectionEl);
    });
  }

  function openTerms(type, triggerButton) {
    const data = termsData[type];

    if (!data) {
      return;
    }

    lastFocusedButton = triggerButton || null;

    renderTerms(data);

    modal.classList.add('is-open');
    modal.setAttribute('aria-hidden', 'false');
    document.body.classList.add('terms-modal-open');

    setTimeout(function() {
      modalCard.focus();
    }, 0);
  }

  function closeTerms() {
    modal.classList.remove('is-open');
    modal.setAttribute('aria-hidden', 'true');
    document.body.classList.remove('terms-modal-open');

    if (lastFocusedButton) {
      lastFocusedButton.focus();
    }
  }

  document.querySelectorAll('.terms-open-btn').forEach(function(button) {
    button.addEventListener('click', function(event) {
      event.preventDefault();
      event.stopPropagation();

      openTerms(button.dataset.terms, button);
    });
  });

  document.querySelectorAll('[data-terms-close]').forEach(function(closeButton) {
    closeButton.addEventListener('click', function() {
      closeTerms();
    });
  });

  document.addEventListener('keydown', function(event) {
    if (event.key === 'Escape' && modal.classList.contains('is-open')) {
      closeTerms();
    }
  });
})();
</script>

<div id="layer" style="display:none;position:fixed;overflow:hidden;z-index:1;-webkit-overflow-scrolling:touch;">
<img src="//t1.daumcdn.net/postcode/resource/images/close.png" id="btnCloseLayer" style="cursor:pointer;position:absolute;right:-3px;top:-3px;z-index:1" onclick="closeDaumPostcode()" alt="닫기 버튼">
</div>

<script src="//t1.daumcdn.net/mapjsapi/bundle/postcode/prod/postcode.v2.js"></script>
<script>
    // 우편번호 찾기 화면을 넣을 element
    var element_layer = document.getElementById('layer');

    function closeDaumPostcode() {
        // iframe을 넣은 element를 안보이게 한다.
        element_layer.style.display = 'none';
    }

    function execDaumPostcode() {
        new daum.Postcode({
            oncomplete: function(data) {
                // 검색결과 항목을 클릭했을때 실행할 코드를 작성하는 부분.

                // 각 주소의 노출 규칙에 따라 주소를 조합한다.
                // 내려오는 변수가 값이 없는 경우엔 공백('')값을 가지므로, 이를 참고하여 분기 한다.
                var addr = ''; // 주소 변수
                var extraAddr = ''; // 참고항목 변수

                //사용자가 선택한 주소 타입에 따라 해당 주소 값을 가져온다.
                if (data.userSelectedType === 'R') { // 사용자가 도로명 주소를 선택했을 경우
                    addr = data.roadAddress;
                } else { // 사용자가 지번 주소를 선택했을 경우(J)
                    addr = data.jibunAddress;
                }

                // 사용자가 선택한 주소가 도로명 타입일때 참고항목을 조합한다.
                if(data.userSelectedType === 'R'){
                    // 법정동명이 있을 경우 추가한다. (법정리는 제외)
                    // 법정동의 경우 마지막 문자가 "동/로/가"로 끝난다.
                    if(data.bname !== '' && /[동|로|가]$/g.test(data.bname)){
                        extraAddr += data.bname;
                    }
                    // 건물명이 있고, 공동주택일 경우 추가한다.
                    if(data.buildingName !== '' && data.apartment === 'Y'){
                        extraAddr += (extraAddr !== '' ? ', ' + data.buildingName : data.buildingName);
                    }
                    // 표시할 참고항목이 있을 경우, 괄호까지 추가한 최종 문자열을 만든다.
                    if(extraAddr !== ''){
                        extraAddr = ' (' + extraAddr + ')';
                    }
                    //(주의)address1에 참고항목이 보여지도록 수정
                    // 조합된 참고항목을 해당 필드에 넣는다.
                    //(수정) document.getElementById("address2").value = extraAddr;
                
                } 
                //(수정) else {
                //(수정)    document.getElementById("address2").value = '';
                //(수정) }

                // 우편번호와 주소 정보를 해당 필드에 넣는다.
                document.getElementById('zipcode').value = data.zonecode;
                //(수정) + extraAddr를 추가해서 address1에 참고항목이 보여지도록 수정
                document.getElementById("address1").value = addr + extraAddr;
                // 커서를 상세주소 필드로 이동한다.
                document.getElementById("address2").focus();
                
                //주소 안내 메시지 초기화
                document.getElementById('zipcode').dispatchEvent(new Event('input'));
                document.getElementById('address1').dispatchEvent(new Event('input'));

                // iframe을 넣은 element를 안보이게 한다.
                // (autoClose:false 기능을 이용한다면, 아래 코드를 제거해야 화면에서 사라지지 않는다.)
                element_layer.style.display = 'none';
            },
            width : '100%',
            height : '100%',
            maxSuggestItems : 5
        }).embed(element_layer);

        // iframe을 넣은 element를 보이게 한다.
        element_layer.style.display = 'block';

        // iframe을 넣은 element의 위치를 화면의 가운데로 이동시킨다.
        initLayerPosition();
    }

    // 브라우저의 크기 변경에 따라 레이어를 가운데로 이동시키고자 하실때에는
    // resize이벤트나, orientationchange이벤트를 이용하여 값이 변경될때마다 아래 함수를 실행 시켜 주시거나,
    // 직접 element_layer의 top,left값을 수정해 주시면 됩니다.
    function initLayerPosition(){
        var width = 300; //우편번호서비스가 들어갈 element의 width
        var height = 400; //우편번호서비스가 들어갈 element의 height
        var borderWidth = 5; //샘플에서 사용하는 border의 두께

        // 위에서 선언한 값들을 실제 element에 넣는다.
        element_layer.style.width = width + 'px';
        element_layer.style.height = height + 'px';
        element_layer.style.border = borderWidth + 'px solid';
        // 실행되는 순간의 화면 너비와 높이 값을 가져와서 중앙에 뜰 수 있도록 위치를 계산한다.
        element_layer.style.left = (((window.innerWidth || document.documentElement.clientWidth) - width)/2 - borderWidth) + 'px';
        element_layer.style.top = (((window.innerHeight || document.documentElement.clientHeight) - height)/2 - borderWidth) + 'px';
    }
</script>
<script>
/* =========================================================
   SIGNUP LEFT PANEL SCROLL FOLLOW + FOOTER STOP
   - 티커 지나기 전: 일반 위치
   - 티커 지난 후: 헤더 아래 fixed
   - footer 만나면 위로 밀어서 침범 방지
========================================================= */
(function () {
  var body = document.body;
  if (!body || !body.classList.contains('signup-body')) return;

  var root = document.documentElement;
  var panel = document.querySelector('.signup-left-panel');
  var nav = document.querySelector('.bs-navbar');
  var ticker = document.querySelector('.bs-ticker.bs-ticker--flap');
  var footer = document.querySelector('.bs-footer') || document.querySelector('footer');

  if (!panel) return;

  var navH = 56;
  var tickerH = 64;
  var lockPoint = 64;
  var footerGap = 18;

  function px(value) {
    return Math.round(value) + 'px';
  }

  function measure() {
    navH = nav ? nav.getBoundingClientRect().height : 56;
    tickerH = ticker ? ticker.getBoundingClientRect().height : 64;

    root.style.setProperty('--signup-nav-h', px(navH));
    root.style.setProperty('--signup-ticker-h', px(tickerH));

    /*
      티커가 헤더 뒤로 완전히 지나간 시점부터 fixed 전환
    */
    if (ticker) {
      var tickerTop = ticker.getBoundingClientRect().top + window.pageYOffset;
      lockPoint = tickerTop + tickerH - navH;
    } else {
      lockPoint = tickerH;
    }

    update();
  }

  function update() {
    var y = window.pageYOffset || window.scrollY || 0;

    if (window.innerWidth <= 900) {
      body.classList.remove('signup-left-is-fixed');
      root.style.setProperty('--signup-left-footer-push', '0px');
      return;
    }

    if (y >= lockPoint) {
      body.classList.add('signup-left-is-fixed');
    } else {
      body.classList.remove('signup-left-is-fixed');
      root.style.setProperty('--signup-left-footer-push', '0px');
      return;
    }

    /*
      footer 침범 방지
      fixed 패널의 하단이 footer 상단에 닿으면 패널을 위로 밀어올림
    */
    if (footer) {
      var panelH = panel.getBoundingClientRect().height;
      var panelBottom = navH + panelH;
      var footerTopInViewport = footer.getBoundingClientRect().top;

      var overlap = panelBottom + footerGap - footerTopInViewport;

      if (overlap > 0) {
        root.style.setProperty('--signup-left-footer-push', px(-overlap));
      } else {
        root.style.setProperty('--signup-left-footer-push', '0px');
      }
    }
  }

  measure();

  window.addEventListener('load', measure);
  window.addEventListener('resize', measure);
  window.addEventListener('scroll', update, { passive: true });
})();
</script>
<%@ include file="/WEB-INF/views/common/footer.jsp" %>