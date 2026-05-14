<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>

<c:set var="pageTitle" value="매치 신청 관리" />
<c:set var="useSidebar" value="user" />
<c:set var="activeSide" value="match-applications" />
<c:set var="pageCss" value="match-application-list.css" />

<%@ include file="/WEB-INF/views/common/header_dashboard.jsp" %>

<section class="ma-main">

  <div class="ma-head">
    <div>
      <div class="ma-eyebrow">MATCH APPLICATIONS</div>
      <h1>매치 신청 관리</h1>
      <p>내가 만든 매치에 신청한 상대팀 목록입니다.</p>
    </div>
  </div>

  <c:choose>
    <c:when test="${empty list}">
      <div class="ma-empty">
        아직 들어온 매치 신청이 없습니다.
      </div>
    </c:when>

    <c:otherwise>
      <div class="ma-list">
        <c:forEach var="a" items="${list}">
         	<div class="ma-card"
					     data-url="${ctx}/com/match/detail.do?match_num=${a.match_num}"
					     tabindex="0">

            <div class="ma-club">
              <div class="ma-club-img">
                <c:choose>
                  <c:when test="${not empty a.applicant_club_photo}">
                    <img src="${ctx}/upload/${a.applicant_club_photo}" alt="클럽 사진">
                  </c:when>
                  <c:otherwise>
                    <span>CLUB</span>
                  </c:otherwise>
                </c:choose>
              </div>

              <div>
                <div class="ma-club-name">
                  <c:out value="${a.applicant_club_name}" />
                </div>
                <div class="ma-applied-date">
                  신청일 · <fmt:formatDate value="${a.applied_at}" pattern="yyyy.MM.dd HH:mm" />
                </div>
              </div>
            </div>

            <div class="ma-match">
              <div class="ma-match-title">
                <c:out value="${a.match_title}" />
              </div>

              <div class="ma-meta">
                <span>📍 <c:out value="${a.stadium_name}" /></span>
                <span>
                  🗓 <fmt:formatDate value="${a.res_date}" pattern="yyyy.MM.dd" />
                  ${fn:substring(a.res_time, 0, 2)}:00 ~ ${fn:substring(a.res_time, 2, 4)}:00
                </span>
              </div>
            </div>

            <div class="ma-status">
              <c:choose>
                <c:when test="${a.status == 1}">
                  <span class="ma-badge wait">대기</span>
                </c:when>
                <c:when test="${a.status == 2}">
                  <span class="ma-badge accept">승인</span>
                </c:when>
                <c:when test="${a.status == 3}">
                  <span class="ma-badge reject">거절</span>
                </c:when>
                <c:when test="${a.status == 4}">
                  <span class="ma-badge cancel">취소</span>
                </c:when>
              </c:choose>
            </div>

            <div class="ma-actions">
              <c:if test="${a.status == 1}">
                <form method="post" action="${ctx}/com/match/application/accept.do">
                  <input type="hidden" name="apply_num" value="${a.apply_num}">
                  <button type="submit" class="ma-btn accept">승인</button>
                </form>

                <form method="post" action="${ctx}/com/match/application/reject.do">
                  <input type="hidden" name="apply_num" value="${a.apply_num}">
                  <button type="submit" class="ma-btn reject">거절</button>
                </form>
              </c:if>
            </div>

          </div>
        </c:forEach>
      </div>
    </c:otherwise>
  </c:choose>

</section>

<script>
window.addEventListener('DOMContentLoaded', function () {

    // 카드 클릭 시 매치 상세 페이지로 이동
    document.querySelectorAll('.ma-card[data-url]').forEach(function (card) {
        card.addEventListener('click', function () {
            location.href = this.dataset.url;
        });

        card.addEventListener('keydown', function (event) {
            if (event.key === 'Enter') {
                location.href = this.dataset.url;
            }
        });
    });

    // 승인/거절 버튼 클릭 시 카드 이동 막기
    document.querySelectorAll('.ma-actions, .ma-actions form, .ma-actions button')
            .forEach(function (el) {
                el.addEventListener('click', function (event) {
                    event.stopPropagation();
                });
            });

});
</script>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>