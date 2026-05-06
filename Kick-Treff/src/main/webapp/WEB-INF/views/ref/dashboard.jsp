<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>
<%--
  ════════════════════════════════════════════════════════════════
   REF-MAIN-DASHBOARD · ref/dashboard.jsp
   심판 대시보드 (URL: /ref/dashboard.do)

   영역:
     1. WELCOME BANNER (이름 + 총 진행 매치 수)
     2. 기록 입력 대기 (빨간 강조)
     3. 다가오는 매치
     4. 최근 진행한 매치
  ════════════════════════════════════════════════════════════════
--%>
<c:set var="pageTitle"  value="심판 대시보드" />
<c:set var="useSidebar" value="ref" />
<c:set var="activeSide" value="ref-dashboard" />
<c:set var="pageCss"    value="ref-dashboard.css" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

  <%-- ══ WELCOME BANNER ══ --%>
  <section class="welcome-banner">
    <div class="wb-left">
      <div class="wb-greet">REFEREE DASHBOARD</div>
      <div class="wb-name">
        HELLO, <span class="hl"><c:out value="${dashboard.nickname}"/></span> 님
      </div>
      <div class="wb-tags">
        <div class="wb-tag">
          <span class="icon">🏁</span> 총 진행 매치: ${dashboard.totalRefereedCount}경기
        </div>
      </div>
    </div>
    <div class="wb-right empty">
      <div class="wb-team-logo">🧑‍⚖️</div>
      <div class="wb-team-name">REFEREE</div>
      <div class="wb-team-sub">공정한 판정</div>
    </div>
  </section>

  <%-- ══ 1. 기록 입력 대기 (빨간 강조) ══ --%>
  <section class="ref-pending-section">
    <div class="ref-section-header">
      <div class="ref-section-title">⏳ 기록 입력 대기</div>
      <c:if test="${not empty dashboard.pendingMatches}">
        <span class="ref-pending-count">${fn:length(dashboard.pendingMatches)}건</span>
      </c:if>
    </div>

    <c:choose>
      <c:when test="${empty dashboard.pendingMatches}">
        <div class="bs-empty">
          <div class="bs-empty-icon">✅</div>
          <div class="bs-empty-msg">모든 경기 기록이 입력 완료되었습니다</div>
        </div>
      </c:when>
      <c:otherwise>
        <div class="ref-match-list ref-pending">
          <c:forEach var="m" items="${dashboard.pendingMatches}">
            <a class="ref-match-item" href="${ctx}/ref/record.do?matchNum=${m.matchNum}">
              <div class="ref-match-date">
                <div class="rmd-date"><fmt:formatDate value="${m.matchDate}" pattern="MM.dd"/></div>
                <div class="rmd-day"><c:out value="${m.weekday}"/></div>
              </div>
              <div class="ref-match-info">
                <div class="ref-match-time"><c:out value="${m.timeLabel}"/></div>
                <div class="ref-match-teams">
                  <c:out value="${m.homeClubName}"/>
                  <span class="vs">VS</span>
                  <c:out value="${m.awayClubName}"/>
                </div>
                <div class="ref-match-venue">📍 <c:out value="${m.venue}"/></div>
              </div>
              <div class="ref-match-action">
                <span class="ref-action-badge urgent">기록 입력 →</span>
              </div>
            </a>
          </c:forEach>
        </div>
      </c:otherwise>
    </c:choose>
  </section>

  <%-- ══ 2. 다가오는 매치 ══ --%>
  <section class="ref-upcoming-section">
    <div class="ref-section-header">
      <div class="ref-section-title">📅 다가오는 매치</div>
      <a class="ref-section-more" href="${ctx}/ref/assigned.do">전체 보기 →</a>
    </div>

    <c:choose>
      <c:when test="${empty dashboard.upcomingMatches}">
        <div class="bs-empty">
          <div class="bs-empty-icon">📅</div>
          <div class="bs-empty-msg">예정된 매치가 없습니다</div>
        </div>
      </c:when>
      <c:otherwise>
        <div class="ref-match-list">
          <c:forEach var="m" items="${dashboard.upcomingMatches}">
            <a class="ref-match-item" href="${ctx}/com/match/detail.do?matchNum=${m.matchNum}">
              <div class="ref-match-date">
                <div class="rmd-date"><fmt:formatDate value="${m.matchDate}" pattern="MM.dd"/></div>
                <div class="rmd-day"><c:out value="${m.weekday}"/></div>
              </div>
              <div class="ref-match-info">
                <div class="ref-match-time"><c:out value="${m.timeLabel}"/></div>
                <div class="ref-match-teams">
                  <c:out value="${m.homeClubName}"/>
                  <span class="vs">VS</span>
                  <c:out value="${m.awayClubName}"/>
                </div>
                <div class="ref-match-venue">📍 <c:out value="${m.venue}"/></div>
              </div>
              <div class="ref-match-action">
                <span class="ref-action-badge">예정</span>
              </div>
            </a>
          </c:forEach>
        </div>
      </c:otherwise>
    </c:choose>
  </section>

  <%-- ══ 3. 최근 진행한 매치 ══ --%>
  <section class="ref-completed-section">
    <div class="ref-section-header">
      <div class="ref-section-title">📜 최근 진행한 매치</div>
      <a class="ref-section-more" href="${ctx}/ref/completed.do">전체 보기 →</a>
    </div>

    <c:choose>
      <c:when test="${empty dashboard.completedMatches}">
        <div class="bs-empty">
          <div class="bs-empty-icon">📜</div>
          <div class="bs-empty-msg">완료된 매치 기록이 없습니다</div>
        </div>
      </c:when>
      <c:otherwise>
        <div class="ref-match-list">
          <c:forEach var="m" items="${dashboard.completedMatches}">
            <a class="ref-match-item" href="${ctx}/com/match/detail.do?matchNum=${m.matchNum}">
              <div class="ref-match-date">
                <div class="rmd-date"><fmt:formatDate value="${m.matchDate}" pattern="MM.dd"/></div>
                <div class="rmd-day"><c:out value="${m.weekday}"/></div>
              </div>
              <div class="ref-match-info">
                <div class="ref-match-time"><c:out value="${m.timeLabel}"/></div>
                <div class="ref-match-teams">
                  <c:out value="${m.homeClubName}"/>
                  <span class="score">${m.scoreLabel}</span>
                  <c:out value="${m.awayClubName}"/>
                </div>
                <div class="ref-match-venue">📍 <c:out value="${m.venue}"/></div>
              </div>
              <div class="ref-match-action">
                <span class="ref-action-badge done">✅ 완료</span>
              </div>
            </a>
          </c:forEach>
        </div>
      </c:otherwise>
    </c:choose>
  </section>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
