<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<c:set var="pageTitle" value="내 소속 구장" />
<c:set var="activeNav" value="match" />
<c:set var="useSidebar" value="ref" />
<c:set var="activeSide" value="ref-stadiums" />
<c:set var="pageCss" value="ref-dashboard.css" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="ref-dashboard-page">

  <section class="rd-section">
    <div class="rd-section-head">
      <div>
        <div class="rd-section-kicker">MY STADIUMS</div>
        <h2 class="rd-section-title">내 소속 구장</h2>
      </div>
      <p class="rd-section-sub">
        내가 담당자로 배정된 구장 목록입니다.
      </p>
    </div>

    <c:choose>
      <c:when test="${empty list}">
        <div class="rd-empty">
          <div class="rd-empty-icon">🏟️</div>
          <div class="rd-empty-title">배정된 구장이 없습니다</div>
          <p>관리자에게 구장 배정을 요청하세요.</p>
        </div>
      </c:when>

      <c:otherwise>
        <div class="rd-stadium-grid">
          <c:forEach var="s" items="${list}">
            <article class="rd-stadium-card">

              <div class="rd-stadium-top">
                <c:choose>
                  <c:when test="${s.s_type == 1}">
                    <span class="rd-sport sport-football">FOOTBALL</span>
                  </c:when>
                  <c:when test="${s.s_type == 2}">
                    <span class="rd-sport sport-futsal">FUTSAL</span>
                  </c:when>
                  <c:otherwise>
                    <span class="rd-sport sport-etc">ETC</span>
                  </c:otherwise>
                </c:choose>

                <c:choose>
                  <c:when test="${s.status == 1}">
                    <span class="rd-status status-available">
                      <span class="rd-dot"></span>운영중
                    </span>
                  </c:when>
                  <c:when test="${s.status == 2}">
                    <span class="rd-status status-suspended">
                      <span class="rd-dot"></span>중지
                    </span>
                  </c:when>
                  <c:otherwise>
                    <span class="rd-status status-unknown">
                      <span class="rd-dot"></span>미확인
                    </span>
                  </c:otherwise>
                </c:choose>
              </div>	

              <h3>
                <c:out value="${s.name}" />
              </h3>

              <p>
                <c:out value="${s.address}" />
              </p>

              <div class="rd-stadium-meta">
                <span>☎ <c:out value="${s.phone}" /></span>
                <span>⏱ ${s.open_time}:00 ~ ${s.close_time}:00</span>
                <span>₩ <fmt:formatNumber value="${s.fee}" pattern="#,###" /></span>
              </div>

            </article>
          </c:forEach>
        </div>
      </c:otherwise>
    </c:choose>
  </section>

</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>