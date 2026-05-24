<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="로그인" />
<c:set var="pageCss" value="login.css" />
<c:set var="pageJs" value="pages/login.js" />

<c:set var="bodyClass" value="login-body" />
<c:set var="mainClass" value="login-main" />

<c:set var="hideLoginButton" value="true" />
<c:set var="hideSignupButton" value="false" />
<c:set var="hideFooter" value="true" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<%-- ══════════════════ 페이지 본문 (3단) ══════════════════ --%>
<div class="login-page">

  <%-- ─ LEFT: 비주얼 + 통계 ─ --%>
  <div class="left-panel">
    <div class="left-top">
      <div class="left-eyebrow">아마추어 축구·풋살 통합 관리 플랫폼</div>
      <div class="left-title">
        KICK<br>
        <span class="inv">-TREFF</span><br>
        PLATFORM
      </div>
      <p class="left-desc">
        팀 생성부터 매칭, 경기 기록,<br>
        개인 스탯, 랭킹까지.<br>
        아마추어 축구의 모든 것을 하나에서.
      </p>
    </div>
	<div class="left-stats">
	  <div class="ls-item">
	    <div class="ls-val lime js-count"
	         data-count-target="${empty totalClubCount ? 0 : totalClubCount}">0</div>
	    <div class="ls-label">등록 팀</div>
	  </div>
	
	  <div class="ls-item">
	    <div class="ls-val js-count"
	         data-count-target="${empty totalUserCount ? 0 : totalUserCount}">0</div>
	    <div class="ls-label">플레이어</div>
	  </div>
	
	  <div class="ls-item">
	    <div class="ls-val js-count"
	         data-count-target="${empty totalGameCount ? 0 : totalGameCount}">0</div>
	    <div class="ls-label">이번달 경기</div>
	</div>
	</div>
  </div>

  <%-- ─ CENTER: 폼 ─ --%>
  <div class="center-panel">
    <div class="form-accent-bar"></div>

    <div class="form-header">
      <div class="form-eyebrow">Welcome Back</div>
      <div class="form-title">로그인</div>
   
    </div>

    <%--
      TODO: 회원 담당자가 action을 /com/login.do 로 바꾸고
             SH.properties 또는 본인 properties에 매핑 등록
    --%>
    <form method="post" action="${ctx}/users/loginUser.do">

      <%-- 에러 메시지 (request scope) --%>
      <c:if test="${not empty errorMsg}">
        <div class="form-global-error">
          ✕ <c:out value="${errorMsg}"/>
        </div>
      </c:if>

      <%-- 아이디 --%>
      <div class="form-group">
        <label class="form-label" for="login_id">아이디</label>
        <div class="input-wrap">
          <input class="form-input" type="text" id="login_id" name="login_id"
                 placeholder="아이디를 입력하세요"
                 maxlength="20" required>
          <span class="input-icon">◎</span>
        </div>
      </div>

      <%-- 비밀번호 --%>
      <div class="form-group">
        <label class="form-label" for="passwd">비밀번호</label>
        <div class="input-wrap">
          <input class="form-input" type="password" id="passwd" name="passwd"
                 placeholder="비밀번호를 입력하세요"
                 maxlength="50" required>
          <span class="input-icon" title="비밀번호 보기">◉</span>
        </div>
      </div>

      <%-- 옵션 --%>
      <div class="form-options">
        <label class="form-check">
          <input type="checkbox" name="remember" value="Y" class="check-input">
          <div class="check-box">
            <span class="check-icon">✓</span>
          </div>
          <span class="check-label">로그인 상태 유지</span>
        </label>
		<a class="form-forgot" href="${ctx}/users/findAccountForm.do">아이디 · 비밀번호 찾기</a>
      </div>

      <%-- 제출 --%>
      <button type="submit" class="btn-submit">
        ▶ &nbsp;로그인
      </button>

    </form>

    <%-- 구분선 --%>
    <div class="form-divider">
      <div class="divider-line"></div>
      <span class="divider-text">또는</span>
      <div class="divider-line"></div>
    </div>

    <%-- 회원가입 안내 --%>
    <div class="form-register">
      처음 오셨나요? &nbsp;
      <a href="${ctx}/users/registerUserForm.do"">회원가입하기 →</a>
    </div>

    <%-- 하단 링크 --%>
	<div class="form-links">
	  <a class="form-link" href="${ctx}/com/about.do">서비스 소개</a>
	  <div class="form-link-sep"></div>
	
	  <a class="form-link kt-policy-open" href="#" data-policy-open="terms" role="button">이용약관</a>
	  <div class="form-link-sep"></div>
	
	  <a class="form-link kt-policy-open" href="#" data-policy-open="privacy" role="button">개인정보처리방침</a>
	  <div class="form-link-sep"></div>
	
	  <a class="form-link" href="${ctx}/com/cs/main.do">고객센터</a>
	</div>
  </div>

  <%-- ─ RIGHT: 특장점 ─ --%>
  <div class="right-panel">
    <div class="right-eyebrow">KICK-TREFF와 함께하면</div>

    <div class="feature-list">
      <div class="feature-item highlight">
        <div class="fi-num">01</div>
        <div class="fi-content">
          <div class="fi-title">팀 통합 관리</div>
          <div class="fi-desc">팀 생성부터 팀원 모집, 출석 관리, 전술 게시판까지 클럽 운영의 모든 것을 한 곳에서.</div>
        </div>
      </div>
      <div class="feature-item">
        <div class="fi-num">02</div>
        <div class="fi-content">
          <div class="fi-title">스마트 매칭</div>
          <div class="fi-desc">지역, 티어, 종목 기반 팀간 매칭. 공인 심판이 배정되어 공정한 경기를 보장합니다.</div>
        </div>
      </div>
      <div class="feature-item">
        <div class="fi-num">03</div>
        <div class="fi-content">
          <div class="fi-title">개인 스탯 &amp; 티어</div>
          <div class="fi-desc">골, 어시스트, MOM, 매너 점수를 누적해 Bronze부터 Diamond까지 티어를 쌓아가세요.</div>
        </div>
      </div>
      <div class="feature-item">
        <div class="fi-num">04</div>
        <div class="fi-content">
          <div class="fi-title">공인 심판 경기 기록</div>
          <div class="fi-desc">인증된 REF 계정이 공식 스코어와 기록을 등록해 신뢰할 수 있는 데이터를 제공합니다.</div>
        </div>
      </div>
    </div>

    <div class="right-quote">
      <div class="rq-text">"단톡방과 엑셀로 팀을 관리하던 시대는 끝났다. 이제 KICK-TREFF 하나면 충분합니다."</div>
      <div class="rq-author">— 서울 유나이티드 FC 팀장, 최**</div>
    </div>
  </div>

</div>
<%@ include file="/WEB-INF/views/common/footer.jsp" %>