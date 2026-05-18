<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>

<c:set var="pageTitle" value="내 경기 목록" />
<c:set var="useSidebar" value="user" />
<c:set var="activeSide" value="my-match-list" />
<c:set var="pageCss" value="club-match-list.css" />

<%@ include file="/WEB-INF/views/common/header_dashboard.jsp" %>

<section class="cm-main">

  <div class="cm-head">
    <div>
      <div class="cm-eyebrow">MY MATCHES</div>
      <h1>내 경기 목록</h1>
      <p>내가 참가하기로 한 경기 일정을 확인하세요.</p>
    </div>
  </div>

  <%-- 필터 --%>
  <div class="cm-filter-tabs">
    <a href="${ctx}/match/myMatchList.do"
       class="cm-filter-tab ${empty matchStatus ? 'on' : ''}">
      전체
    </a>


    <a href="${ctx}/match/myMatchList.do?matchStatus=2"
       class="cm-filter-tab ${matchStatus == '2' ? 'on' : ''}">
      확정
    </a>

    <a href="${ctx}/match/myMatchList.do?matchStatus=3"
       class="cm-filter-tab ${matchStatus == '3' ? 'on' : ''}">
      종료
    </a>
  </div>

  <c:choose>
    <c:when test="${empty list}">
      <div class="cm-empty">
        조건에 맞는 경기가 없습니다.
      </div>
    </c:when>

    <c:otherwise>
      <div class="cm-list">
        <c:forEach var="m" items="${list}">
          <div class="cm-card"
               data-url="${ctx}/com/match/detail.do?match_num=${m.match_num}"
               tabindex="0">

            <div class="cm-left">
              <div class="cm-title">
                <c:out value="${m.match_title}" />
              </div>

              <div class="cm-teams">
                <strong><c:out value="${m.home_name}" /></strong>
                <span>VS</span>
                <strong>
                  <c:choose>
                    <c:when test="${empty m.away_name}">
                      상대팀 모집중
                    </c:when>
                    <c:otherwise>
                      <c:out value="${m.away_name}" />
                    </c:otherwise>
                  </c:choose>
                </strong>
              </div>

              <div class="cm-meta">
                <span>📍 <c:out value="${m.stadiumName}" /></span>

                <span>
                  🗓 <fmt:formatDate value="${m.res_date}" pattern="yyyy.MM.dd" />
                  ${fn:substring(m.res_time, 0, 2)}:00 ~ ${fn:substring(m.res_time, 2, 4)}:00
                </span>

                <span>
                  <c:choose>
                    <c:when test="${m.s_type == 1}">⚽ 축구</c:when>
                    <c:when test="${m.s_type == 2}">🥅 풋살</c:when>
                  </c:choose>
                </span>
              </div>
            </div>

           <div class="cm-status">
			  <c:choose>
			    <c:when test="${m.status == 1}">
			      <div class="cm-status-badge wait">
			        <span class="cm-status-dot"></span>
			        예정
			      </div>
			    </c:when>
			    <c:when test="${m.status == 2}">
			      <div class="cm-status-badge confirmed">
			        <span class="cm-status-dot"></span>
			        확정됨
			      </div>
			    </c:when>
			    <c:when test="${m.status == 3}">
			      <div class="cm-status-badge done">
			        <span class="cm-status-dot"></span>
			        종료
			      </div>
			    </c:when>
			  </c:choose>
			</div>
			
			<div class="cm-actions">
			  <div class="cm-join-badge">
			    <span class="cm-join-icon">✓</span>
			    <span class="cm-join-text">참가확정</span>
			  </div>
			</div>

          </div>
        </c:forEach>
      </div>
    </c:otherwise>
  </c:choose>

</section>

<script>
window.addEventListener('DOMContentLoaded', function () {
    document.querySelectorAll('.cm-card[data-url]').forEach(function (card) {
        card.addEventListener('click', function () {
            location.href = this.dataset.url;
        });

        card.addEventListener('keydown', function (event) {
            if (event.key === 'Enter') {
                location.href = this.dataset.url;
            }
        });
    });
});
</script>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>