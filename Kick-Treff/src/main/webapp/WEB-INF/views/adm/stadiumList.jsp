<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>

<c:set var="pageTitle"  value="관리자 구장 관리" />
<c:set var="activeNav"  value="match" />
<c:set var="useSidebar" value="admin" />
<c:set var="activeSide" value="adm-stadiums" />
<c:set var="pageCss"    value="admin-stadium.css" />
<c:set var="pagingCss"  value="paging-util.css" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>
<div class="as-stadium-list-page">

<section class="as-hero">
  <div>
    <div class="as-eyebrow">ADM · STADIUM MANAGEMENT</div>
    <h1 class="as-title">STADIUM CONTROL</h1>
    <p class="as-desc">
      구장 운영 상태와 배정 심판, 예약/매치 현황을 관리합니다.
      폐쇄 처리 전에는 모집중·확정 매치 존재 여부를 먼저 확인합니다.
    </p>
  </div>

  <div class="as-hero-actions">
    <a class="bs-btn bs-btn-ghost bs-btn-sm" href="${ctx}/adm/dashboard.do">대시보드</a>
    <a class="bs-btn bs-btn-outline-lime bs-btn-sm" href="${ctx}/adm/stadium/createForm.do">구장 등록</a>
  </div>
</section>

<section class="as-stat-grid">
  <a class="as-stat-card" href="${ctx}/adm/stadium/list.do">
    <span class="as-stat-label">현재 검색 결과</span>
    <strong class="as-stat-value"><fmt:formatNumber value="${count}" /></strong>
    <span class="as-stat-sub">filtered rows</span>
  </a>

  <a class="as-stat-card success" href="${ctx}/adm/stadium/list.do?status=1">
    <span class="as-stat-label">AVAILABLE</span>
    <strong class="as-stat-value"><fmt:formatNumber value="${availableCount}" /></strong>
    <span class="as-stat-sub">운영 구장</span>
  </a>

  <a class="as-stat-card warning" href="${ctx}/adm/stadium/list.do?status=2">
    <span class="as-stat-label">SUSPENDED</span>
    <strong class="as-stat-value"><fmt:formatNumber value="${suspendedCount}" /></strong>
    <span class="as-stat-sub">점검/일시중지</span>
  </a>

  <a class="as-stat-card danger" href="${ctx}/adm/stadium/list.do?status=3">
    <span class="as-stat-label">DELETED</span>
    <strong class="as-stat-value"><fmt:formatNumber value="${deletedCount}" /></strong>
    <span class="as-stat-sub">폐쇄 구장</span>
  </a>
</section>

<section class="as-sport-grid">
  <a class="as-sport-chip ${sportType eq '1' ? 'on' : ''}" href="${ctx}/adm/stadium/list.do?sportType=1">
    <span>축구</span><strong><fmt:formatNumber value="${footballCount}" /></strong>
  </a>
  <a class="as-sport-chip ${sportType eq '2' ? 'on' : ''}" href="${ctx}/adm/stadium/list.do?sportType=2">
    <span>풋살</span><strong><fmt:formatNumber value="${futsalCount}" /></strong>
  </a>
</section>

<section class="as-filter-panel">
  <form class="as-filter-form" action="${ctx}/adm/stadium/list.do" method="get">
    <div class="as-filter-row">
      <div class="form-group">
        <label class="bs-label" for="status">구장 상태</label>
        <select class="bs-select" id="status" name="status">
          <option value="">전체</option>
          <option value="1" <c:if test="${status eq '1'}">selected</c:if>>AVAILABLE</option>
          <option value="2" <c:if test="${status eq '2'}">selected</c:if>>SUSPENDED</option>
          <option value="3" <c:if test="${status eq '3'}">selected</c:if>>DELETED</option>
        </select>
      </div>

      <div class="form-group">
        <label class="bs-label" for="sportType">종목</label>
        <select class="bs-select" id="sportType" name="sportType">
          <option value="">전체</option>
          <option value="1" <c:if test="${sportType eq '1'}">selected</c:if>>축구</option>
          <option value="2" <c:if test="${sportType eq '2'}">selected</c:if>>풋살</option>
        </select>
      </div>

      <div class="form-group">
        <label class="bs-label" for="sort">정렬</label>
        <select class="bs-select" id="sort" name="sort">
          <option value="latest" <c:if test="${sort eq 'latest'}">selected</c:if>>최근 등록순</option>
          <option value="name" <c:if test="${sort eq 'name'}">selected</c:if>>구장명순</option>
          <option value="fee" <c:if test="${sort eq 'fee'}">selected</c:if>>대관료 낮은순</option>
          <option value="status" <c:if test="${sort eq 'status'}">selected</c:if>>상태순</option>
        </select>
      </div>
    </div>

    <div class="as-filter-row as-filter-row--search">
      <div class="form-group as-filter-keyword">
        <label class="bs-label" for="keyword">검색어</label>
        <input class="bs-input" type="text" id="keyword" name="keyword"
               value="${fn:escapeXml(keyword)}"
               placeholder="구장명, 주소, 심판 닉네임으로 검색">
      </div>

      <div class="as-filter-actions">
        <button class="bs-btn bs-btn-primary bs-btn-md" type="submit">검색</button>
        <a class="bs-btn bs-btn-ghost bs-btn-md" href="${ctx}/adm/stadium/list.do">초기화</a>
      </div>
    </div>
  </form>
</section>

<section class="as-table-panel">
  <div class="as-panel-head">
    <div>
      <div class="as-panel-kicker">STADIUM LIST</div>
      <h2 class="as-panel-title">구장 목록</h2>
    </div>
    <span class="as-panel-count">총 <fmt:formatNumber value="${count}" />개</span>
  </div>

  <c:choose>
    <c:when test="${empty stadiumList}">
      <div class="as-empty">
        <div class="as-empty-icon">🏟️</div>
        <div class="as-empty-title">구장 데이터가 없습니다.</div>
        <p class="as-empty-desc">검색 조건을 변경하거나 STADIUMS 더미 데이터를 확인하세요.</p>
      </div>
    </c:when>

    <c:otherwise>
      <div class="as-table">
        <div class="as-thead">
          <div>No.</div>
          <div>구장</div>
          <div>종목</div>
          <div>상태</div>
          <div>운영시간</div>
          <div>대관료</div>
          <div>담당 심판</div>
          <div>예약</div>
          <div>관리</div>
        </div>

        <c:forEach var="s" items="${stadiumList}">
          <div class="as-row">
            <div class="as-cell as-num">#<c:out value="${s.stadiumNum}" /></div>

            <div class="as-cell">
              <div class="as-stadium-name"><c:out value="${s.displayName}" /></div>
              <div class="as-stadium-address"><c:out value="${s.displayAddress}" /></div>
              <div class="as-stadium-phone"><c:out value="${s.displayPhone}" /></div>
            </div>

            <div class="as-cell">
              <span class="as-sport ${s.sportTypeBadgeClass}">
                <c:out value="${s.sportTypeLabel}" />
              </span>
            </div>

            <div class="as-cell">
              <span class="as-status ${s.statusBadgeClass}">
                <span class="as-dot"></span>
                <c:out value="${s.statusLabel}" />
              </span>
            </div>

            <div class="as-cell as-mono">
              <c:out value="${s.operatingTimeLabel}" />
            </div>

            <div class="as-cell as-fee">
              <fmt:formatNumber value="${s.fee}" />원
            </div>

            <div class="as-cell">
              <div class="as-ref-name"><c:out value="${s.displayRefNickname}" /></div>
              <div class="as-ref-id">@<c:out value="${s.displayRefLoginId}" /></div>
            </div>

            <div class="as-cell">
              <div class="as-count-main"><fmt:formatNumber value="${s.upcomingReservationCount}" /> 예정</div>
              <div class="as-count-sub"><fmt:formatNumber value="${s.reservationCount}" /> total</div>
            </div>

            <div class="as-cell">
              <a class="as-action" href="${ctx}/adm/stadium/detail.do?stadium_num=${s.stadiumNum}">
                상세
              </a>
            </div>
          </div>
        </c:forEach>
      </div>

      <div class="as-paging">
        ${pagingHtml}
      </div>
    </c:otherwise>
  </c:choose>
</section>

</div>
<!-- /.as-stadium-list-page -->
<%@ include file="/WEB-INF/views/common/footer.jsp" %>