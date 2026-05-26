<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>

<c:set var="pageTitle" value="내 매치 신청" />
<c:set var="useSidebar" value="user" />
<c:set var="activeSide" value="my-match-applications" />
<c:set var="pageCss" value="match-application-list.css" />

<%@ include file="/WEB-INF/views/common/header_dashboard.jsp" %>

<section class="ma-main">

  <div class="ma-head">
    <div>
      <div class="ma-eyebrow">MY APPLICATIONS</div>
      <h1>내 매치 신청</h1>
      <p>우리 팀이 신청한 매치와 승인 상태를 확인하세요.</p>
    </div>
  </div>

  <c:choose>
    <c:when test="${empty list}">
      <div class="ma-empty">
        아직 신청한 매치가 없습니다.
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
				    <c:when test="${not empty a.home_photo}">
				
				      <c:choose>
				        <%-- 외부 URL --%>
				        <c:when test="${fn:startsWith(a.home_photo, 'http://') or fn:startsWith(a.home_photo, 'https://')}">
				          <c:set var="homePhotoSrc" value="${a.home_photo}" />
				        </c:when>
				
				        <%-- /upload/a.png, /uploads/club/a.png --%>
				        <c:when test="${fn:startsWith(a.home_photo, '/')}">
				          <c:set var="homePhotoSrc" value="${ctx}${a.home_photo}" />
				        </c:when>
				
				        <%-- upload/a.png, uploads/club/a.png --%>
				        <c:when test="${fn:startsWith(a.home_photo, 'upload/') or fn:startsWith(a.home_photo, 'uploads/')}">
				          <c:set var="homePhotoSrc" value="${ctx}/${a.home_photo}" />
				        </c:when>
				
				        <%-- 파일명만 있는 경우 --%>
				        <c:otherwise>
				          <c:set var="homePhotoSrc" value="${ctx}/upload/${a.home_photo}" />
				        </c:otherwise>
				      </c:choose>
				
				      <img src="${homePhotoSrc}" alt="홈팀 로고"
				           onerror="this.remove();this.parentElement.innerHTML='<span>HOME</span>';">
				
				    </c:when>
				    <c:otherwise>
				      <span>HOME</span>
				    </c:otherwise>
				  </c:choose>
				</div>

              <div>
                <div class="ma-club-name">
                  <c:out value="${a.home_name}" />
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
                  <span class="ma-badge wait application-badge">대기</span>
                </c:when>
                <c:when test="${a.status == 2}">
                  <span class="ma-badge accept application-badge">승인</span>
                </c:when>
                <c:when test="${a.status == 3}">
                  <span class="ma-badge reject application-badge">거절</span>
                </c:when>
                <c:when test="${a.status == 4}">
                  <span class="ma-badge cancel application-badge">취소</span>
                </c:when>
              </c:choose>
            </div>

            <div class="ma-actions">
			  <c:choose>
			    <c:when test="${a.status == 1}">
				  <span class="ma-mini-text">승인 대기중</span>
				
				  <c:if test="${role == 2}">
				    <button type="button"
				            class="ma-btn cancel app-cancel-btn"
				            data-apply-num="${a.apply_num}">
				      신청 취소
				    </button>
				  </c:if>
				</c:when>
			
			    <c:when test="${a.status == 2}">
			      <span class="ma-mini-text accept">매치 확정</span>
			    </c:when>
			
			    <c:when test="${a.status == 3}">
			      <span class="ma-mini-text reject">신청 거절</span>
			    </c:when>
			
			    <c:when test="${a.status == 4}">
			      <span class="ma-mini-text cancel">신청 취소됨</span>
			    </c:when>
			  </c:choose>
			</div>

          </div>
        </c:forEach>
      </div>
    </c:otherwise>
  </c:choose>

</section>

<script>
window.addEventListener('DOMContentLoaded', function () {

    // 카드 클릭 시 매치 상세 페이지 이동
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

    // 취소 버튼 클릭 시 카드 이동 막기
    document.querySelectorAll('.ma-actions, .ma-actions button')
            .forEach(function (el) {
                el.addEventListener('click', function (event) {
                    event.stopPropagation();
                });
            });

    // 신청 취소 비동기 처리
    document.querySelectorAll('.app-cancel-btn').forEach(function (btn) {
        btn.addEventListener('click', function (event) {
            event.stopPropagation();

            if (!confirm('매치 신청을 취소하시겠습니까?')) {
                return;
            }

            const applyNum = this.dataset.applyNum;
            const card = this.closest('.ma-card');
            const badge = card.querySelector('.application-badge');
            const actions = card.querySelector('.ma-actions');

            const params = new URLSearchParams();
            params.append('apply_num', applyNum);

            fetch('${ctx}/com/match/application/cancel.do', {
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
                if (data.result !== 'success') {
                    alert(data.message || '취소 처리 중 오류가 발생했습니다.');
                    return;
                }

                // 배지 변경
                badge.classList.remove('wait', 'accept', 'reject');
                badge.classList.add('cancel');
                badge.textContent = '취소';

                // 버튼 영역 변경
                actions.innerHTML = '<span class="ma-mini-text cancel">신청 취소됨</span>';

                alert('매치 신청을 취소했습니다.');
            })
            .catch(function () {
                alert('서버 통신 중 오류가 발생했습니다.');
            });
        });
    });

});
</script>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>