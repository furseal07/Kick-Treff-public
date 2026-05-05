<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>
<%--
  ════════════════════════════════════════════════════════════════
   ADM-MAIN-DASHBOARD · adm/dashboard.jsp
   관리자 대시보드 (URL: /adm/dashboard.do)

   영역:
     1. WELCOME BANNER   (관리자 + 운영일수)
     2. 처리 대기         (신고 / 문의) ← 빨간 강조
     3. 운영 통계 5분할   (회원/클럽/매치/매출/이탈률)
     4. 신규 가입 + 최근 매치 (2분할)
     5. 최근 공지사항
  ════════════════════════════════════════════════════════════════
--%>
<c:set var="pageTitle"  value="관리자 대시보드" />
<c:set var="useSidebar" value="admin" />
<c:set var="activeSide" value="adm-dashboard" />
<c:set var="pageCss"    value="adm-dashboard.css" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

  <%-- ══ WELCOME BANNER ══ --%>
  <section class="welcome-banner">
    <div class="wb-left">
      <div class="wb-greet">ADMIN DASHBOARD</div>
      <div class="wb-name">
        HELLO, <span class="hl"><c:out value="${adminName}"/></span> 님
      </div>
      <div class="wb-tags">
        <div class="wb-tag">
          <span class="icon">📅</span>
          운영 시작: <c:out value="${operatingSinceDate}"/> (${operatingDays}일째)
        </div>
      </div>
    </div>
    <div class="wb-right empty">
      <div class="wb-team-logo">⚙️</div>
      <div class="wb-team-name">ADMIN</div>
      <div class="wb-team-sub">시스템 관리</div>
    </div>
  </section>

  <%-- ══ 처리 대기 (빨간 강조) ══ --%>
  <section class="adm-pending-section">
    <div class="adm-section-head">
      <div class="adm-section-title">🚨 처리 대기</div>
      <div class="adm-section-sub">즉시 응답이 필요한 항목</div>
    </div>

    <div class="adm-pending-grid">

      <a class="adm-pending-card" href="${ctx}/adm/report/list.do">
        <div class="adm-pc-icon">⚠️</div>
        <div class="adm-pc-body">
          <div class="adm-pc-label">신고 처리 대기</div>
          <div class="adm-pc-count">
            <span class="num">${pendingReportCount}</span>
            <span class="unit">건</span>
          </div>
          <div class="adm-pc-action">바로 처리 →</div>
        </div>
      </a>

      <a class="adm-pending-card" href="${ctx}/adm/inquiry/list.do">
        <div class="adm-pc-icon">💬</div>
        <div class="adm-pc-body">
          <div class="adm-pc-label">문의 답변 대기</div>
          <div class="adm-pc-count">
            <span class="num">${pendingInquiryCount}</span>
            <span class="unit">건</span>
          </div>
          <div class="adm-pc-action">답변 작성 →</div>
        </div>
      </a>

    </div>
  </section>

  <%-- ══ 운영 통계 (5분할) ══ --%>
  <section class="adm-stats-section">
    <div class="adm-section-head">
      <div class="adm-section-title">📊 운영 통계</div>
      <a class="adm-section-more" href="${ctx}/adm/stats.do">상세 통계 →</a>
    </div>

    <div class="adm-stats-grid">
      <c:forEach var="entry" items="${stats}">
        <c:set var="stat" value="${entry.value}" />
        <div class="adm-stat-card">
          <div class="adm-stat-label"><c:out value="${stat.label}"/></div>
          <div class="adm-stat-value"><c:out value="${stat.value}"/></div>
          <div class="adm-stat-meta">
            <span class="adm-stat-change ${fn:startsWith(stat.change, '-') ? 'down' : 'up'}">
              <c:out value="${stat.change}"/>
            </span>
            <span class="adm-stat-period"><c:out value="${stat.period}"/></span>
          </div>
        </div>
      </c:forEach>
    </div>
  </section>

  <%-- ══ 신규 가입 회원 + 최근 매치 (2분할) ══ --%>
  <section class="adm-grid-2col">

    <%-- 신규 가입 회원 --%>
    <div class="adm-panel">
      <div class="adm-panel-head">
        <div class="adm-panel-title">👤 신규 가입 회원</div>
        <a class="adm-panel-more" href="${ctx}/adm/user/list.do">전체 →</a>
      </div>
      <div class="adm-panel-body">
        <c:choose>
          <c:when test="${empty newUsers}">
            <div class="bs-empty">
              <div class="bs-empty-icon">👤</div>
              <div class="bs-empty-msg">신규 가입 회원이 없습니다</div>
            </div>
          </c:when>
          <c:otherwise>
            <div class="adm-list">
              <c:forEach var="u" items="${newUsers}">
                <a class="adm-list-item" href="${ctx}/adm/user/detail.do?userNum=${u.userNum}">
                  <div class="adm-list-icon">👤</div>
                  <div class="adm-list-body">
                    <div class="adm-list-title"><c:out value="${u.nickname}"/></div>
                    <div class="adm-list-sub">@<c:out value="${u.loginId}"/></div>
                  </div>
                  <div class="adm-list-meta">
                    <fmt:formatDate value="${u.createdAt}" pattern="MM.dd"/>
                  </div>
                </a>
              </c:forEach>
            </div>
          </c:otherwise>
        </c:choose>
      </div>
    </div>

    <%-- 최근 매치 --%>
    <div class="adm-panel">
      <div class="adm-panel-head">
        <div class="adm-panel-title">⚽ 최근 매치</div>
        <a class="adm-panel-more" href="${ctx}/adm/match/list.do">전체 →</a>
      </div>
      <div class="adm-panel-body">
        <c:choose>
          <c:when test="${empty recentMatches}">
            <div class="bs-empty">
              <div class="bs-empty-icon">⚽</div>
              <div class="bs-empty-msg">최근 매치가 없습니다</div>
            </div>
          </c:when>
          <c:otherwise>
            <div class="adm-list">
              <c:forEach var="m" items="${recentMatches}">
                <a class="adm-list-item" href="${ctx}/com/match/detail.do?matchNum=${m.matchNum}">
                  <div class="adm-list-icon ${m.status eq '예정' ? 'lime' : ''}">
                    <c:choose>
                      <c:when test="${m.status eq '예정'}">📅</c:when>
                      <c:otherwise>✅</c:otherwise>
                    </c:choose>
                  </div>
                  <div class="adm-list-body">
                    <div class="adm-list-title"><c:out value="${m.title}"/></div>
                    <div class="adm-list-sub">📍 <c:out value="${m.venue}"/></div>
                  </div>
                  <div class="adm-list-meta">
                    <fmt:formatDate value="${m.date}" pattern="MM.dd"/>
                  </div>
                </a>
              </c:forEach>
            </div>
          </c:otherwise>
        </c:choose>
      </div>
    </div>

  </section>

  <%-- ══ 최근 공지사항 ══ --%>
  <section class="adm-notice-section">
    <div class="adm-panel">
      <div class="adm-panel-head">
        <div class="adm-panel-title">📢 최근 공지사항</div>
        <a class="adm-panel-more" href="${ctx}/adm/notice/list.do">관리 →</a>
      </div>
      <div class="adm-panel-body">
        <c:choose>
          <c:when test="${empty notices}">
            <div class="bs-empty">
              <div class="bs-empty-icon">📢</div>
              <div class="bs-empty-msg">공지사항이 없습니다</div>
            </div>
          </c:when>
          <c:otherwise>
            <div class="adm-notice-list">
              <c:forEach var="n" items="${notices}">
                <a class="adm-notice-item" href="${ctx}/adm/notice/detail.do?noticeNum=${n.noticeNum}">
                  <span class="adm-notice-tag">공지</span>
                  <span class="adm-notice-title"><c:out value="${n.title}"/></span>
                  <span class="adm-notice-date">
                    <fmt:formatDate value="${n.date}" pattern="MM.dd"/>
                  </span>
                </a>
              </c:forEach>
            </div>
          </c:otherwise>
        </c:choose>
      </div>
    </div>
  </section>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
