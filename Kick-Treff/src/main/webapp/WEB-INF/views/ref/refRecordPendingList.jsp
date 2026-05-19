<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>

<c:set var="pageTitle" value="기록 입력 대기" />
<c:set var="activeNav" value="match" />
<c:set var="useSidebar" value="ref" />
<c:set var="activeSide" value="ref-pending" />
<c:set var="pageCss" value="ref-dashboard.css" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="ref-dashboard-page">

  <section class="rd-section">
    <div class="rd-section-head">
      <div>
        <div class="rd-section-kicker">PENDING RECORDS</div>
        <h2 class="rd-section-title">기록 입력 대기</h2>
      </div>
      <p class="rd-section-sub">
        확정 경기 중 경기 시간이 지났고 아직 결과가 등록되지 않은 경기입니다.
      </p>
    </div>

    <c:choose>
      <c:when test="${empty list}">
        <div class="rd-empty">
          <div class="rd-empty-icon">🧾</div>
          <div class="rd-empty-title">기록 입력 대기 경기가 없습니다</div>
          <p>현재 결과를 입력해야 하는 경기가 없습니다.</p>
        </div>
      </c:when>

      <c:otherwise>
        <div class="rd-match-list">
          <c:forEach var="m" items="${list}">

            <div class="rd-match-card pending">

              <div class="rd-match-date">
                <strong>
                  <fmt:formatDate value="${m.res_date}" pattern="MM.dd" />
                </strong>
                <span>대기</span>
              </div>

              <div class="rd-match-main">
                <div class="rd-match-title">
                  <c:out value="${m.match_title}" />
                </div>

                <div class="rd-match-teams">
                  <c:out value="${m.home_name}" />
                  <span>VS</span>
                  <c:out value="${m.away_name}" />
                </div>

                <div class="rd-match-meta">
                  <span>
                    ⏱ ${fn:substring(m.res_time, 0, 2)}:00 ~ ${fn:substring(m.res_time, 2, 4)}:00
                  </span>

                  <span>
                    📍 <c:out value="${m.stadiumName}" />
                  </span>

                  <span>
                    <c:choose>
                      <c:when test="${m.s_type == 1}">축구</c:when>
                      <c:when test="${m.s_type == 2}">풋살</c:when>
                    </c:choose>
                  </span>

                  <span>
                    <c:choose>
                      <c:when test="${m.tier == 1}">Bronze</c:when>
                      <c:when test="${m.tier == 2}">Silver</c:when>
                      <c:when test="${m.tier == 3}">Gold</c:when>
                      <c:when test="${m.tier == 4}">Platinum</c:when>
                      <c:when test="${m.tier == 5}">Diamond</c:when>
                    </c:choose>
                  </span>
                </div>
              </div>

              <div class="rd-match-action">
                <a class="rd-action-badge urgent"
                   href="${ctx}/ref/recordForm.do?match_num=${m.match_num}">
                  경기결과 기입 →
                </a>

                <a class="rd-action-badge"
                   href="${ctx}/com/match/detail.do?match_num=${m.match_num}">
                  상세보기
                </a>
              </div>

            </div>

          </c:forEach>
        </div>
      </c:otherwise>
    </c:choose>

  </section>

</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>