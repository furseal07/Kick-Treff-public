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
			     data-apply-num="${a.apply_num}"
			     data-match-num="${a.match_num}"
			     data-url="${ctx}/com/match/detail.do?match_num=${a.match_num}"
			     tabindex="0">

            <div class="ma-club">
              <div class="ma-club-img">
				  <c:choose>
				    <c:when test="${not empty a.applicant_club_photo}">
				
				      <c:choose>
				        <%-- 외부 URL --%>
				        <c:when test="${fn:startsWith(a.applicant_club_photo, 'http://') or fn:startsWith(a.applicant_club_photo, 'https://')}">
				          <c:set var="applicantClubPhotoSrc" value="${a.applicant_club_photo}" />
				        </c:when>
				
				        <%-- /upload/a.png, /uploads/club/a.png --%>
				        <c:when test="${fn:startsWith(a.applicant_club_photo, '/')}">
				          <c:set var="applicantClubPhotoSrc" value="${ctx}${a.applicant_club_photo}" />
				        </c:when>
				
				        <%-- upload/a.png, uploads/club/a.png --%>
				        <c:when test="${fn:startsWith(a.applicant_club_photo, 'upload/') or fn:startsWith(a.applicant_club_photo, 'uploads/')}">
				          <c:set var="applicantClubPhotoSrc" value="${ctx}/${a.applicant_club_photo}" />
				        </c:when>
				
				        <%-- 파일명만 있는 경우 --%>
				        <c:otherwise>
				          <c:set var="applicantClubPhotoSrc" value="${ctx}/upload/${a.applicant_club_photo}" />
				        </c:otherwise>
				      </c:choose>
				
				      <img src="${applicantClubPhotoSrc}" alt="클럽 사진"
				           onerror="this.remove();this.parentElement.innerHTML='<span>CLUB</span>';">
				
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
			  <c:if test="${a.status == 1}">
			    <button type="button"
			            class="ma-btn accept app-action-btn"
			            data-apply-num="${a.apply_num}"
			            data-match-num="${a.match_num}"
			            data-status="2">
			      승인
			    </button>
			
			    <button type="button"
			            class="ma-btn reject app-action-btn"
			            data-apply-num="${a.apply_num}"
			            data-match-num="${a.match_num}"
			            data-status="3">
			      거절
			    </button>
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
    document.querySelectorAll('.ma-actions, .ma-actions button')
            .forEach(function (el) {
                el.addEventListener('click', function (event) {
                    event.stopPropagation();
                });
            });

    // 승인/거절 비동기 처리
    document.querySelectorAll('.app-action-btn').forEach(function (btn) {
        btn.addEventListener('click', function (event) {
            event.stopPropagation();

            const applyNum = this.dataset.applyNum;
            const matchNum = this.dataset.matchNum;
            const status = this.dataset.status;

            const card = this.closest('.ma-card');
            const badge = card.querySelector('.application-badge');
            const actions = card.querySelector('.ma-actions');

            const message = status === '2'
                ? '이 팀을 승인하시겠습니까? 승인하면 같은 경기의 다른 신청은 자동 거절됩니다.'
                : '이 신청을 거절하시겠습니까?';

            if (!confirm(message)) {
                return;
            }

            const params = new URLSearchParams();
            params.append('apply_num', applyNum);
            params.append('status', status);

            fetch('${ctx}/com/match/application/update.do', {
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
                    alert(data.message || '처리 중 오류가 발생했습니다.');
                    return;
                }

                // 승인 처리
                if (status === '2') {
                    badge.classList.remove('wait', 'reject', 'cancel');
                    badge.classList.add('accept');
                    badge.textContent = '승인';

                    actions.innerHTML = '';

                    // 같은 경기의 다른 신청 카드 제거
                    document.querySelectorAll('.ma-card[data-match-num="' + matchNum + '"]')
                            .forEach(function (otherCard) {
                                if (otherCard.dataset.applyNum !== applyNum) {
                                    otherCard.remove();
                                }
                            });

                    alert('매치 신청을 승인했습니다.');
                    return;
                }

                // 거절 처리
                if (status === '3') {
                    badge.classList.remove('wait', 'accept', 'cancel');
                    badge.classList.add('reject');
                    badge.textContent = '거절';

                    actions.innerHTML = '';

                    alert('매치 신청을 거절했습니다.');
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