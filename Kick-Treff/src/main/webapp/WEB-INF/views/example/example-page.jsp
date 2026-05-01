<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%--
═══════════════════════════════════════════════════════════════════
  KICK-TREFF · example-page.jsp
  ▶ 팀원들이 새 페이지 만들 때 이 파일을 복사해서 시작하세요.

  STEP 1) 페이지 변수 세팅 (pageTitle, activeNav)
  STEP 2) 헤더 인클루드
  STEP 3) 본문 작성 (공통 컴포넌트 클래스 사용)
  STEP 4) 푸터 인클루드
═══════════════════════════════════════════════════════════════════ --%>
<%-- ─ STEP 1: 페이지 메타 정보 ─ --%>
<c:set var="pageTitle" value="매치 찾기" />
<c:set var="activeNav" value="match" />
<%-- 페이지 전용 CSS가 있을 때: <c:set var="pageCss" value="match.css" /> --%>
<%-- 티커 숨기고 싶을 때:    <c:set var="ticker" value="${false}" /> --%>

<%-- ─ STEP 2: 공통 헤더 ─ --%>
<%@ include file="/WEB-INF/views/common/header.jsp" %>

  <%-- ═══ STEP 3: 본문 시작 ═══ --%>

  <%-- 페이지 헤더 --%>
  <div class="pg-header">
    <div class="pg-eyebrow">USR-MATCH-01 · 매치 찾기</div>
    <h1 class="pg-title">FIND YOUR <span class="invert">MATCH</span></h1>
    <p class="pg-desc">지역과 종목으로 필터링해서 우리 팀에 맞는 상대를 찾아보세요.</p>
  </div>

  <%-- 버튼 사용 예시 --%>
  <div class="btn-row" style="margin-bottom: 24px;">
    <button class="bs-btn bs-btn-primary bs-btn-md">▶ 매치 개설</button>
    <button class="bs-btn bs-btn-outline-lime bs-btn-md">검색</button>
    <button class="bs-btn bs-btn-ghost bs-btn-sm">초기화</button>
  </div>

  <%-- 매치 카드 그리드 (반복문 예시) --%>
  <div style="display: grid; grid-template-columns: repeat(3, 1fr); gap: 16px;">
    <c:forEach var="m" items="${matchList}">
      <article class="match-card">
        <header class="match-card-header">
          <span class="match-sport-label">${m.sport} · ${m.format}</span>
          <span class="bs-badge badge-${fn:toLowerCase(m.status)}">
            <span class="bs-dot"></span>${m.statusLabel}
          </span>
        </header>
        <div class="match-card-body">
          <div class="match-teams">
            <div class="match-team">
              <div class="match-team-icon">⚽</div>
              <div class="match-team-name"><c:out value="${m.homeTeamName}"/></div>
            </div>
            <div class="match-vs">VS</div>
            <div class="match-team">
              <div class="match-team-icon">?</div>
              <div class="match-team-name">모집중</div>
            </div>
          </div>
          <div class="match-meta">
            <span>📅 ${m.matchDate}</span>
            <span>📍 ${m.stadiumName}</span>
          </div>
        </div>
      </article>
    </c:forEach>

    <%-- 빈 상태 (요구사항: "검색 결과가 없습니다") --%>
    <c:if test="${empty matchList}">
      <div class="bs-empty" style="grid-column: 1 / -1;">
        <div class="bs-empty-icon">⚽</div>
        <div class="bs-empty-msg">검색 결과가 없습니다</div>
      </div>
    </c:if>
  </div>

  <%-- 페이지네이션 (요구사항 NFR: 페이징 20건) --%>
  <nav class="bs-pager">
    <button class="bs-page-btn" disabled>‹</button>
    <button class="bs-page-btn active">1</button>
    <button class="bs-page-btn">2</button>
    <button class="bs-page-btn">3</button>
    <button class="bs-page-btn">›</button>
  </nav>

  <%-- ═══ STEP 4: 공통 푸터 ═══ --%>
<%@ include file="/WEB-INF/views/common/footer.jsp" %>
