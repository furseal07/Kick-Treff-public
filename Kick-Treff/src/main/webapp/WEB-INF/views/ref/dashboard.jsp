<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>

<c:set var="pageTitle"  value="심판 대시보드" />
<c:set var="activeNav"  value="match" />
<c:set var="useSidebar" value="ref" />
<c:set var="activeSide" value="ref-dashboard" />
<c:set var="pageCss"    value="ref-dashboard.css" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="ref-dashboard-page">

  <section class="rd-hero">
    <div class="rd-hero-main">
      <div class="rd-eyebrow">REF-MAIN · MATCH CONTROL</div>
      <h1 class="rd-title">REFEREE<br>DASHBOARD</h1>
      <p class="rd-desc">
        오늘 기록할 경기, 48시간 내 기록 대기 경기, 이번 주 확정 경기와
        최근 기록 이력을 한 화면에서 확인합니다.
      </p>

      <div class="rd-ref-card">
        <div class="rd-ref-avatar">
		  <c:choose>
		    <c:when test="${not empty dashboard.displayProfileImage}">
		
		      <c:choose>
		        <%-- 외부 URL --%>
		        <c:when test="${fn:startsWith(dashboard.displayProfileImage, 'http://') or fn:startsWith(dashboard.displayProfileImage, 'https://')}">
		          <c:set var="refProfileSrc" value="${dashboard.displayProfileImage}" />
		        </c:when>
		
		        <%-- /upload/a.png, /uploads/profile/a.png, /images/default-profile.png --%>
		        <c:when test="${fn:startsWith(dashboard.displayProfileImage, '/')}">
		          <c:set var="refProfileSrc" value="${ctx}${dashboard.displayProfileImage}" />
		        </c:when>
		
		        <%-- upload/a.png, uploads/profile/a.png, images/default-profile.png --%>
		        <c:when test="${fn:startsWith(dashboard.displayProfileImage, 'upload/') 
		                    or fn:startsWith(dashboard.displayProfileImage, 'uploads/')
		                    or fn:startsWith(dashboard.displayProfileImage, 'images/')}">
		          <c:set var="refProfileSrc" value="${ctx}/${dashboard.displayProfileImage}" />
		        </c:when>
		
		        <%-- 파일명만 있는 경우 --%>
		        <c:otherwise>
		          <c:set var="refProfileSrc" value="${ctx}/upload/${dashboard.displayProfileImage}" />
		        </c:otherwise>
		      </c:choose>
		
		      <img src="${refProfileSrc}" alt="심판 프로필"
		           onerror="this.style.display='none'; this.parentNode.classList.add('no-img');">
		
		    </c:when>
		    <c:otherwise>REF</c:otherwise>
		  </c:choose>
		</div>
        <div class="rd-ref-info">
          <strong><c:out value="${dashboard.displayName}" /></strong>
          <span>@<c:out value="${dashboard.displayLoginId}" /> · REF #<c:out value="${dashboard.refUserNum}" /></span>
        </div>
      </div>
    </div>

    <div class="rd-hero-side">
      <a class="rd-hero-alert" href="#pending">
        <span class="rd-hero-alert-label">기록 대기</span>
        <strong><fmt:formatNumber value="${dashboard.pendingRecordCount}" /></strong>
        <em>48시간 내 처리 필요</em>
      </a>
    </div>
  </section>

  <section class="rd-stat-grid">
    <a class="rd-stat-card today" href="#today">
      <span class="rd-stat-label">오늘 기록 대상</span>
      <strong class="rd-stat-value"><fmt:formatNumber value="${dashboard.todayRecordCount}" /></strong>
      <span class="rd-stat-sub">TODAY · CONFIRMED</span>
    </a>

    <a class="rd-stat-card danger" href="#pending">
      <span class="rd-stat-label">기록 대기</span>
      <strong class="rd-stat-value"><fmt:formatNumber value="${dashboard.pendingRecordCount}" /></strong>
      <span class="rd-stat-sub">경기 종료 후 48시간 이내</span>
    </a>

    <a class="rd-stat-card info" href="#upcoming">
      <span class="rd-stat-label">이번 주 예정</span>
      <strong class="rd-stat-value"><fmt:formatNumber value="${dashboard.weekConfirmedCount}" /></strong>
      <span class="rd-stat-sub">월요일 - 일요일</span>
    </a>

    <a class="rd-stat-card success" href="#history">
      <span class="rd-stat-label">총 기록 경기</span>
      <strong class="rd-stat-value"><fmt:formatNumber value="${dashboard.totalRefereedCount}" /></strong>
      <span class="rd-stat-sub">이번 달 <fmt:formatNumber value="${dashboard.monthRefereedCount}" />건</span>
    </a>
  </section>

  <c:if test="${dashboard.overdueRecordCount > 0}">
    <section class="rd-warning-strip">
      <strong>48시간 초과 미기록 경기</strong>
      <span>
        <fmt:formatNumber value="${dashboard.overdueRecordCount}" />건이 관리자 모니터링 대상으로 넘어갔습니다.
        가능한 경우 관리자에게 처리 상태를 공유하세요.
      </span>
    </section>
  </c:if>

  <section id="stadiums" class="rd-section">
    <div class="rd-section-head">
      <div>
        <div class="rd-section-kicker">MY STADIUMS</div>
        <h2 class="rd-section-title">소속 구장</h2>
      </div>
      <p class="rd-section-sub">
        STADIUMS.user_num 기준으로 연결된 구장입니다.
      </p>
    </div>

    <c:choose>
      <c:when test="${empty dashboard.stadiums}">
        <div class="rd-empty">
          <div class="rd-empty-icon">🏟️</div>
          <div class="rd-empty-title">배정된 구장이 없습니다</div>
          <p>관리자에게 구장 배정을 요청하세요.</p>
        </div>
      </c:when>
      <c:otherwise>
        <div class="rd-stadium-grid">
          <c:forEach var="s" items="${dashboard.stadiums}">
            <article class="rd-stadium-card">
              <div class="rd-stadium-top">
                <span class="rd-sport ${s.sportTypeBadgeClass}">
                  <c:out value="${s.sportTypeLabel}" />
                </span>
                <span class="rd-status ${s.statusBadgeClass}">
                  <span class="rd-dot"></span>
                  <c:out value="${s.statusLabel}" />
                </span>
              </div>
              <h3><c:out value="${s.displayName}" /></h3>
              <p><c:out value="${s.displayAddress}" /></p>
              <div class="rd-stadium-meta">
                <span>☎ <c:out value="${s.displayPhone}" /></span>
                <span>⏱ <c:out value="${s.operatingTimeLabel}" /></span>
                <span>₩ <fmt:formatNumber value="${s.fee}" /></span>
              </div>
            </article>
          </c:forEach>
        </div>
      </c:otherwise>
    </c:choose>
  </section>

  <section id="today" class="rd-section">
    <div class="rd-section-head">
      <div>
        <div class="rd-section-kicker">TODAY RECORD TARGETS</div>
        <h2 class="rd-section-title">오늘 기록 대상 경기</h2>
      </div>
      <p class="rd-section-sub">
        오늘 날짜의 확정 경기 중 아직 결과가 등록되지 않은 경기입니다.
      </p>
    </div>

    <c:choose>
      <c:when test="${empty dashboard.todayMatches}">
        <div class="rd-empty">
          <div class="rd-empty-icon">✅</div>
          <div class="rd-empty-title">오늘 기록할 경기가 없습니다</div>
          <p>오늘 일정이 생기면 이 영역에 표시됩니다.</p>
        </div>
      </c:when>
      <c:otherwise>
        <div class="rd-match-list">
          <c:forEach var="m" items="${dashboard.todayMatches}">
            <a class="rd-match-card today" href="${ctx}/com/match/detail.do?match_num=${m.matchNum}">
              <div class="rd-match-date">
                <strong><fmt:formatDate value="${m.matchDate}" pattern="MM.dd" /></strong>
                <span><c:out value="${m.weekday}" /></span>
              </div>
              <div class="rd-match-main">
                <div class="rd-match-title"><c:out value="${m.displayMatchTitle}" /></div>
                <div class="rd-match-teams">
                  <c:out value="${m.displayHomeClubName}" />
                  <span>VS</span>
                  <c:out value="${m.displayAwayClubName}" />
                </div>
                <div class="rd-match-meta">
                  <span>⏱<c:out value="${fn:substring(m.displayTimeLabel,0,2)}"/>:00~
							<c:out value="${fn:substring(m.displayTimeLabel,2,4)}" />:00</span>
                  <span>📍 <c:out value="${m.displayVenue}" /></span>
                  <span><c:out value="${m.sportTypeLabel}" /></span>
                  <span><c:out value="${m.tierLabel}" /></span>
                </div>
              </div>
              <div class="rd-match-action">
                <span class="rd-action-badge urgent">기록하기 →</span>
              </div>
            </a>
          </c:forEach>
        </div>
      </c:otherwise>
    </c:choose>
  </section>

  <section id="pending" class="rd-section">
    <div class="rd-section-head">
      <div>
        <div class="rd-section-kicker">PENDING RECORDS</div>
        <h2 class="rd-section-title">기록 대기 중 경기</h2>
      </div>
      <p class="rd-section-sub">
        종료된 경기 중 48시간 내 아직 기록되지 않은 경기입니다.
      </p>
    </div>

    <c:choose>
      <c:when test="${empty dashboard.pendingMatches}">
        <div class="rd-empty">
          <div class="rd-empty-icon">🧾</div>
          <div class="rd-empty-title">기록 대기 경기가 없습니다</div>
          <p>모든 경기 기록이 완료되었습니다.</p>
        </div>
      </c:when>
      <c:otherwise>
        <div class="rd-match-list urgent-list">
          <c:forEach var="m" items="${dashboard.pendingMatches}">
            <a class="rd-match-card pending" href="${ctx}/com/match/detail.do?match_num=${m.matchNum}">
              <div class="rd-match-date">
                <strong><fmt:formatDate value="${m.matchDate}" pattern="MM.dd" /></strong>
                <span><c:out value="${m.weekday}" /></span>
              </div>
              <div class="rd-match-main">
                <div class="rd-match-title"><c:out value="${m.displayMatchTitle}" /></div>
                <div class="rd-match-teams">
                  <c:out value="${m.displayHomeClubName}" />
                  <span>VS</span>
                  <c:out value="${m.displayAwayClubName}" />
                </div>
                <div class="rd-match-meta">
                  <span>⏱ <c:out value="${m.displayTimeLabel}" /></span>
                  <span>📍 <c:out value="${m.displayVenue}" /></span>
                  <span class="danger-text"><c:out value="${m.elapsedLabel}" /></span>
                </div>
              </div>
              <div class="rd-match-action">
                <span class="rd-action-badge danger">즉시 기록 →</span>
              </div>
            </a>
          </c:forEach>
        </div>
      </c:otherwise>
    </c:choose>
  </section>

  <section id="upcoming" class="rd-section">
    <div class="rd-section-head">
      <div>
        <div class="rd-section-kicker">UPCOMING MATCHES</div>
        <h2 class="rd-section-title">다가오는 확정 경기</h2>
      </div>
      <p class="rd-section-sub">
        내 구장 또는 내 심판 번호로 배정된 미래 확정 경기입니다.
      </p>
    </div>

    <c:choose>
      <c:when test="${empty dashboard.upcomingMatches}">
        <div class="rd-empty">
          <div class="rd-empty-icon">📅</div>
          <div class="rd-empty-title">예정된 확정 경기가 없습니다</div>
          <p>새 매치가 확정되면 이 영역에 표시됩니다.</p>
        </div>
      </c:when>
      <c:otherwise>
        <div class="rd-match-list">
          <c:forEach var="m" items="${dashboard.upcomingMatches}">
            <a class="rd-match-card" href="${ctx}/com/match/detail.do?match_num=${m.matchNum}">
              <div class="rd-match-date">
                <strong><fmt:formatDate value="${m.matchDate}" pattern="MM.dd" /></strong>
                <span><c:out value="${m.weekday}" /></span>
              </div>
              <div class="rd-match-main">
                <div class="rd-match-title"><c:out value="${m.displayMatchTitle}" /></div>
                <div class="rd-match-teams">
                  <c:out value="${m.displayHomeClubName}" />
                  <span>VS</span>
                  <c:out value="${m.displayAwayClubName}" />
                </div>
                <div class="rd-match-meta">
                  <span>⏱ <c:out value="${fn:substring(m.displayTimeLabel,0,2)}"/>:00~
							<c:out value="${fn:substring(m.displayTimeLabel,2,4)}" />:00</span>
                  <span>📍 <c:out value="${m.displayVenue}" /></span>
                  <span><c:out value="${m.sportTypeLabel}" /></span>
                  <span><c:out value="${m.pnum}" />명</span>
                </div>
              </div>
              <div class="rd-match-action">
                <span class="rd-action-badge info">예정</span>
              </div>
            </a>
          </c:forEach>
        </div>
      </c:otherwise>
    </c:choose>
  </section>

  <section id="history" class="rd-section rd-section-last">
    <div class="rd-section-head">
      <div>
        <div class="rd-section-kicker">RECENT RECORD HISTORY</div>
        <h2 class="rd-section-title">최근 기록 이력</h2>
      </div>
      <p class="rd-section-sub">
        최근 완료 처리된 경기 결과입니다.
      </p>
    </div>

    <c:choose>
      <c:when test="${empty dashboard.completedMatches}">
        <div class="rd-empty">
          <div class="rd-empty-icon">📜</div>
          <div class="rd-empty-title">완료된 기록이 없습니다</div>
          <p>경기 결과를 등록하면 이 영역에 표시됩니다.</p>
        </div>
      </c:when>
      <c:otherwise>
        <div class="rd-history-grid">
          <c:forEach var="m" items="${dashboard.completedMatches}">
            <a class="rd-history-card" href="${ctx}/com/match/detail.do?match_num=${m.matchNum}">
              <div class="rd-history-date">
                <fmt:formatDate value="${m.matchDate}" pattern="yyyy.MM.dd" />
              </div>
              <div class="rd-history-teams">
                <c:out value="${m.displayHomeClubName}" />
                <strong><c:out value="${m.displayScoreLabel}" /></strong>
                <c:out value="${m.displayAwayClubName}" />
              </div>
              <div class="rd-history-meta">
                <span>📍 <c:out value="${m.displayVenue}" /></span>
                <span>COMPLETED</span>
              </div>
            </a>
          </c:forEach>
        </div>
      </c:otherwise>
    </c:choose>
  </section>

</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>