<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>

<c:set var="pageTitle" value="매칭 목록" />
<c:set var="useSidebar" value="user" />
<c:set var="activeSide" value="match-list" />
<c:set var="pageCss" value="club-match-list.css" />

<%@ include file="/WEB-INF/views/common/header_dashboard.jsp" %>

<section class="cm-main">

   	<div class="cm-head">
   	<div>
        <div class="cm-eyebrow">MY CLUB MATCH</div>
        <h1>매칭 목록</h1>
        <p>내 클럽이 참가 중인 매치의 참가 여부를 선택하세요.</p>
      </div>
    </div>

    <c:choose>
      <c:when test="${empty list}">
        <div class="cm-empty">
          현재 참가할 매치가 없습니다.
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
				    👥 ${m.attendance_count} / ${m.pnum}
				  </span>
                </div>
              </div>

              <div class="cm-status">
				  <c:choose>
				    <c:when test="${m.my_attendance_status == 1}">
				      <span class="cm-badge wait attendance-badge">대기</span>
				    </c:when>
				    <c:when test="${m.my_attendance_status == 2}">
				      <span class="cm-badge yes attendance-badge">참가</span>
				    </c:when>
				    <c:when test="${m.my_attendance_status == 3}">
				      <span class="cm-badge no attendance-badge">거절</span>
				    </c:when>
				  </c:choose>
				</div>

             <div class="cm-actions">
				  <button type="button"
				          class="cm-btn yes attendance-btn"
				          data-match-num="${m.match_num}"
				          data-status="2">
				    ✓
				  </button>
				
				  <button type="button"
				          class="cm-btn no attendance-btn"
				          data-match-num="${m.match_num}"
				          data-status="3">
				    ×
				  </button>
				</div>

            </div>
          </c:forEach>
        </div>
      </c:otherwise>
    </c:choose>

</section>

<script>
...
</script>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
<script>
window.addEventListener('DOMContentLoaded', function () {

    // 카드 클릭하면 상세 페이지 이동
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

    // V / X 비동기 처리
    document.querySelectorAll('.attendance-btn').forEach(function (btn) {
        btn.addEventListener('click', function (event) {
            // 버튼 클릭 시 카드 클릭 이벤트 막기
            event.stopPropagation();

            const matchNum = this.dataset.matchNum;
            const status = this.dataset.status;
            const card = this.closest('.cm-card');
            const badge = card.querySelector('.attendance-badge');

            const params = new URLSearchParams();
            params.append('match_num', matchNum);
            params.append('status', status);

            fetch('${ctx}/match/matchAttendanceUpdate.do', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8'
                },
                body: params.toString()
            })
            .then(function (res) {
                return res.json();
            })
            .then(function (data) {
                if (data.result == 'full') {
                    alert(data.message);
                    return;
                }else if(data.result == 'success'){
                	 badge.classList.remove('wait', 'yes', 'no');

                     if (status === '2') {
                         badge.classList.add('yes');
                         badge.textContent = '참가';
                     } else if (status === '3') {
                         badge.classList.add('no');
                         badge.textContent = '거절';
                     }
                     return;
                }

            })
            .catch(function () {
                alert('서버 통신 중 오류가 발생했습니다.');
            });
        });
    });

});
</script>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>