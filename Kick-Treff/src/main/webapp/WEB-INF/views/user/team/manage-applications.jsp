<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<c:set var="pageTitle" value="가입 신청 관리" />
<c:set var="activeNav" value="team" />
<c:set var="useSidebar" value="user" />
<c:set var="activeSide" value="club-apps-manage" />
<c:set var="pageCss" value="team-join-manage-applications.css?v=4" />
<c:set var="ctx" value="${pageContext.request.contextPath}" />

<%@ include file="/WEB-INF/views/common/header_dashboard.jsp" %>

<div class="manage-app-page">

  <section class="manage-app-hero">
    <div class="manage-app-hero-main">
      <div class="manage-app-kicker">LEADER · JOIN REQUESTS</div>
      <h1>가입 신청 관리</h1>
      <p>
        팀에 들어온 가입 신청을 확인하고 승인 또는 거절할 수 있습니다.
        승인 전 신청자가 아직 무소속인지 자동으로 재검증됩니다.
      </p>
    </div>

	<div class="manage-app-summary">
	  <div class="summary-box primary">
	    <span>전체 신청</span>
	    <strong>${allCount}</strong>
	  </div>
	
	  <div class="summary-box">
	    <span>대기중</span>
	    <strong>${pendingCount}</strong>
	  </div>
	
	  <div class="summary-box">
	    <span>승인됨</span>
	    <strong>${approvedCount}</strong>
	  </div>
	</div>
  </section>

  <c:if test="${not empty param.result}">
    <section class="manage-app-alert-wrap">
      <c:choose>
        <c:when test="${param.result eq 'approveSuccess'}">
          <div class="manage-alert success">
            <span>✓</span>
            <p>가입 신청을 승인했습니다. 신청자는 팀원으로 등록되었습니다.</p>
          </div>
        </c:when>

        <c:when test="${param.result eq 'rejectSuccess'}">
          <div class="manage-alert success">
            <span>✓</span>
            <p>가입 신청을 거절했습니다.</p>
          </div>
        </c:when>

        <c:when test="${param.result eq 'methodNotAllowed'}">
          <div class="manage-alert danger">
            <span>!</span>
            <p>올바르지 않은 요청 방식입니다.</p>
          </div>
        </c:when>

        <c:when test="${param.result eq 'invalidRequest'}">
          <div class="manage-alert danger">
            <span>!</span>
            <p>잘못된 요청입니다.</p>
          </div>
        </c:when>

        <c:when test="${param.result eq 'requestNotFound'}">
          <div class="manage-alert danger">
            <span>!</span>
            <p>처리할 수 없는 신청입니다. 권한이 없거나 신청 건이 존재하지 않습니다.</p>
          </div>
        </c:when>

        <c:when test="${param.result eq 'alreadyProcessed'}">
          <div class="manage-alert warning">
            <span>!</span>
            <p>이미 처리된 신청입니다.</p>
          </div>
        </c:when>

        <c:when test="${param.result eq 'userNotActive'}">
          <div class="manage-alert warning">
            <span>!</span>
            <p>정상 상태가 아닌 회원은 승인할 수 없습니다.</p>
          </div>
        </c:when>

        <c:when test="${param.result eq 'userAlreadyInClub'}">
          <div class="manage-alert warning">
            <span>!</span>
            <p>해당 사용자가 이미 다른 클럽에 소속되어 있습니다.</p>
          </div>
        </c:when>
        
        <c:when test="${param.result eq 'clubFull'}">
		 <div class="manage-alert warning">
		   <span>!</span>
		   <p>클럽 정원이 모두 찼습니다. 더 이상 가입 승인을 할 수 없습니다.</p>
		 </div>
		</c:when>

        <c:when test="${param.result eq 'rejectReasonTooLong'}">
          <div class="manage-alert warning">
            <span>!</span>
            <p>거절 사유는 200자 이하로 입력해야 합니다.</p>
          </div>
        </c:when>

        <c:when test="${param.result eq 'approveFailed'}">
          <div class="manage-alert danger">
            <span>!</span>
            <p>승인 처리 중 오류가 발생했습니다.</p>
          </div>
        </c:when>

        <c:when test="${param.result eq 'rejectFailed'}">
          <div class="manage-alert danger">
            <span>!</span>
            <p>거절 처리 중 오류가 발생했습니다.</p>
          </div>
        </c:when>
      </c:choose>
    </section>
  </c:if>

  <section class="manage-app-toolbar">

	<div class="manage-status-tabs" aria-label="가입 신청 상태 필터">
	
	  <c:url var="allUrl" value="/user/team/applications/manage.do">
	    <c:param name="status" value="0" />
	    <c:if test="${not empty keyword}">
	      <c:param name="keyword" value="${keyword}" />
	    </c:if>
	  </c:url>
	  <a class="manage-status-tab ${selectedStatus == 0 ? 'on' : ''}" href="${allUrl}">
	    전체 <span>${allCount}</span>
	  </a>
	
	  <c:url var="pendingUrl" value="/user/team/applications/manage.do">
	    <c:param name="status" value="1" />
	    <c:if test="${not empty keyword}">
	      <c:param name="keyword" value="${keyword}" />
	    </c:if>
	  </c:url>
	  <a class="manage-status-tab pending ${selectedStatus == 1 ? 'on' : ''}" href="${pendingUrl}">
	    대기중 <span>${pendingCount}</span>
	  </a>
	
	  <c:url var="approvedUrl" value="/user/team/applications/manage.do">
	    <c:param name="status" value="2" />
	    <c:if test="${not empty keyword}">
	      <c:param name="keyword" value="${keyword}" />
	    </c:if>
	  </c:url>
	  <a class="manage-status-tab approved ${selectedStatus == 2 ? 'on' : ''}" href="${approvedUrl}">
	    승인됨 <span>${approvedCount}</span>
	  </a>
	
	  <c:url var="rejectedUrl" value="/user/team/applications/manage.do">
	    <c:param name="status" value="3" />
	    <c:if test="${not empty keyword}">
	      <c:param name="keyword" value="${keyword}" />
	    </c:if>
	  </c:url>
	  <a class="manage-status-tab rejected ${selectedStatus == 3 ? 'on' : ''}" href="${rejectedUrl}">
	    거절됨 <span>${rejectedCount}</span>
	  </a>
	
	  <c:url var="canceledUrl" value="/user/team/applications/manage.do">
	    <c:param name="status" value="4" />
	    <c:if test="${not empty keyword}">
	      <c:param name="keyword" value="${keyword}" />
	    </c:if>
	  </c:url>
	  <a class="manage-status-tab canceled ${selectedStatus == 4 ? 'on' : ''}" href="${canceledUrl}">
	    취소됨 <span>${canceledCount}</span>
	  </a>
	
	</div>

    <form class="manage-search" method="get" action="${ctx}/user/team/applications/manage.do">
      <input type="hidden" name="status" value="${selectedStatus}">

      <input type="text"
             name="keyword"
             value="${fn:escapeXml(keyword)}"
             maxlength="50"
             placeholder="닉네임 또는 아이디 검색">

      <button type="submit" class="kt-local-btn ghost">검색</button>

      <c:if test="${not empty keyword}">
        <c:url var="resetUrl" value="/user/team/applications/manage.do">
          <c:param name="status" value="${selectedStatus}" />
        </c:url>
        <a class="kt-local-btn ghost" href="${resetUrl}">초기화</a>
      </c:if>
    </form>

  </section>

  <div class="manage-result-line">
    <span>
      현재 조건
      <strong>${totalCount}</strong>건
    </span>

    <c:if test="${not empty keyword}">
      <span class="manage-chip">
        검색어:
        <c:out value="${keyword}" />
      </span>
    </c:if>

    <c:if test="${selectedStatus == 1}">
      <span class="manage-chip accent">미처리 신청만 표시 중</span>
    </c:if>
  </div>

  <c:choose>
    <c:when test="${empty joinRequestList}">
      <section class="manage-empty">
        <div class="empty-mark">⚽</div>

        <c:choose>
          <c:when test="${selectedStatus == 1}">
            <h2>처리 대기 중인 가입 신청이 없습니다</h2>
            <p>새로운 가입 신청이 들어오면 이 화면에서 승인 또는 거절할 수 있습니다.</p>
          </c:when>

          <c:otherwise>
            <h2>가입 신청 내역이 없습니다</h2>
            <p>현재 필터 조건에 맞는 신청 내역이 없습니다.</p>
          </c:otherwise>
        </c:choose>

        <a class="kt-local-btn accent" href="${ctx}/user/team/applications/manage.do">
          대기 신청 보기
        </a>
      </section>
    </c:when>

    <c:otherwise>
      <section class="manage-app-list">

        <c:forEach var="app" items="${joinRequestList}">
          <article class="manage-app-card status-${app.statusClass}">

            <div class="applicant-profile">
              <button type="button"
                      class="applicant-avatar-btn"
                      onclick="openApplicantModal('applicant-modal-${app.requestId}')"
                      aria-label="신청자 프로필 보기">

                <c:choose>
				  <c:when test="${not empty app.userProfileImage}">
				
				    <c:choose>
				      <%-- 외부 URL --%>
				      <c:when test="${fn:startsWith(app.userProfileImage, 'http://') or fn:startsWith(app.userProfileImage, 'https://')}">
				        <c:set var="appUserProfileSrc" value="${app.userProfileImage}" />
				      </c:when>
				
				      <%-- /upload/a.png, /uploads/profile/a.png --%>
				      <c:when test="${fn:startsWith(app.userProfileImage, '/')}">
				        <c:set var="appUserProfileSrc" value="${ctx}${app.userProfileImage}" />
				      </c:when>
				
				      <%-- upload/a.png, uploads/profile/a.png --%>
				      <c:when test="${fn:startsWith(app.userProfileImage, 'upload/') or fn:startsWith(app.userProfileImage, 'uploads/')}">
				        <c:set var="appUserProfileSrc" value="${ctx}/${app.userProfileImage}" />
				      </c:when>
				
				      <%-- 파일명만 있는 경우 --%>
				      <c:otherwise>
				        <c:set var="appUserProfileSrc" value="${ctx}/upload/${app.userProfileImage}" />
				      </c:otherwise>
				    </c:choose>
				
				    <img class="applicant-avatar"
				         src="${appUserProfileSrc}"
				         alt="${fn:escapeXml(app.userNickname)} 프로필"
				         onerror="this.style.display='none';">
				
				  </c:when>
				
				  <c:otherwise>
				    <span class="applicant-avatar fallback">
				      <c:out value="${fn:substring(app.userNickname, 0, 1)}" />
				    </span>
				  </c:otherwise>
				</c:choose>
              </button>

              <button type="button"
                      class="profile-open-btn"
                      onclick="openApplicantModal('applicant-modal-${app.requestId}')">
                프로필 보기
              </button>
            </div>

            <div class="manage-card-main">

              <div class="manage-card-head">
                <div class="applicant-title-area">
                  <div class="applicant-name-row">
                    <button type="button"
                            class="applicant-name"
                            onclick="openApplicantModal('applicant-modal-${app.requestId}')">
                      <c:out value="${app.userNickname}" />
                    </button>

                    <span class="join-state-badge ${app.statusClass}">
                      <span class="state-dot"></span>
                      <c:out value="${app.statusLabel}" />
                    </span>

                    <span class="user-state-badge ${app.userStatusClass}">
                      <c:out value="${app.userStatusLabel}" />
                    </span>
                  </div>

                  <div class="applicant-meta">
                    <span>포지션 <strong>${app.primaryPositionLabel}</strong></span>
                    <span class="tier-badge tier-${app.userTierClass}">
                      <c:out value="${app.userTierLabel}" />
                    </span>
                    <span>
                      신청일
                      <fmt:formatDate value="${app.requestedAt}" pattern="yyyy.MM.dd HH:mm" />
                    </span>

                    <c:if test="${not empty app.processedAt}">
                      <span>
                        처리일
                        <fmt:formatDate value="${app.processedAt}" pattern="yyyy.MM.dd HH:mm" />
                      </span>
                    </c:if>
                  </div>
                </div>

                <div class="manage-card-actions">
                  <c:choose>
                    <c:when test="${app.approvable}">
                      <form method="post"
                            action="${ctx}/user/team/applications/approve.do"
                            onsubmit="return confirm('이 가입 신청을 승인하시겠습니까? 승인 후 해당 사용자는 팀원으로 등록됩니다.');">

                        <input type="hidden" name="requestId" value="${app.requestId}">
                        <input type="hidden" name="status" value="${selectedStatus}">
                        <input type="hidden" name="page" value="${currentPage}">

                        <c:if test="${not empty keyword}">
                          <input type="hidden" name="keyword" value="${fn:escapeXml(keyword)}">
                        </c:if>

                        <button type="submit" class="kt-local-btn accent">
                          승인
                        </button>
                      </form>
                    </c:when>

                    <c:when test="${app.approvalBlocked}">
                      <button type="button" class="kt-local-btn disabled" disabled>
                        승인 불가
                      </button>
                    </c:when>
                  </c:choose>
                </div>
              </div>

              <c:if test="${app.approvalBlocked}">
                <div class="blocked-box">
                  <strong>승인 제한</strong>
                  <p><c:out value="${app.approvalBlockReason}" /></p>
                </div>
              </c:if>

              <div class="request-message-box">
                <div class="box-label">신청 메시지</div>

                <c:choose>
                  <c:when test="${not empty app.requestMessage}">
                    <p><c:out value="${app.requestMessage}" /></p>
                  </c:when>

                  <c:otherwise>
                    <p class="muted">작성한 자기소개 또는 가입 사유가 없습니다.</p>
                  </c:otherwise>
                </c:choose>
              </div>

              <c:if test="${app.status == 3 and not empty app.rejectReason}">
                <div class="reject-reason-box">
                  <div class="box-label">거절 사유</div>
                  <p><c:out value="${app.rejectReason}" /></p>
                </div>
              </c:if>

              <c:if test="${app.rejectable}">
                <form class="reject-inline-form"
                      method="post"
                      action="${ctx}/user/team/applications/reject.do"
                      onsubmit="return confirm('이 가입 신청을 거절하시겠습니까?');">

                  <input type="hidden" name="requestId" value="${app.requestId}">
                  <input type="hidden" name="status" value="${selectedStatus}">
                  <input type="hidden" name="page" value="${currentPage}">

                  <c:if test="${not empty keyword}">
                    <input type="hidden" name="keyword" value="${fn:escapeXml(keyword)}">
                  </c:if>

                  <input type="text"
                         name="rejectReason"
                         maxlength="200"
                         placeholder="거절 사유 입력 선택, 최대 200자">

                  <button type="submit" class="kt-local-btn danger">
                    거절
                  </button>
                </form>
              </c:if>

            </div>
          </article>

          <div class="applicant-modal" id="applicant-modal-${app.requestId}" aria-hidden="true">
            <div class="applicant-modal-backdrop"
                 onclick="closeApplicantModal('applicant-modal-${app.requestId}')"></div>

            <div class="applicant-modal-panel" role="dialog" aria-modal="true">
              <button type="button"
                      class="modal-close"
                      onclick="closeApplicantModal('applicant-modal-${app.requestId}')"
                      aria-label="닫기">
                ×
              </button>

              <div class="modal-profile-head">
                <c:choose>
				  <c:when test="${not empty app.userProfileImage}">
				
				    <c:choose>
				      <%-- 외부 URL --%>
				      <c:when test="${fn:startsWith(app.userProfileImage, 'http://') or fn:startsWith(app.userProfileImage, 'https://')}">
				        <c:set var="appModalProfileSrc" value="${app.userProfileImage}" />
				      </c:when>
				
				      <%-- /upload/a.png, /uploads/profile/a.png --%>
				      <c:when test="${fn:startsWith(app.userProfileImage, '/')}">
				        <c:set var="appModalProfileSrc" value="${ctx}${app.userProfileImage}" />
				      </c:when>
				
				      <%-- upload/a.png, uploads/profile/a.png --%>
				      <c:when test="${fn:startsWith(app.userProfileImage, 'upload/') or fn:startsWith(app.userProfileImage, 'uploads/')}">
				        <c:set var="appModalProfileSrc" value="${ctx}/${app.userProfileImage}" />
				      </c:when>
				
				      <%-- 파일명만 있는 경우 --%>
				      <c:otherwise>
				        <c:set var="appModalProfileSrc" value="${ctx}/upload/${app.userProfileImage}" />
				      </c:otherwise>
				    </c:choose>
				
				    <img class="modal-avatar"
				         src="${appModalProfileSrc}"
				         alt="${fn:escapeXml(app.userNickname)} 프로필"
				         onerror="this.style.display='none';">
				
				  </c:when>
				
				  <c:otherwise>
				    <div class="modal-avatar fallback">
				      <c:out value="${fn:substring(app.userNickname, 0, 1)}" />
				    </div>
				  </c:otherwise>
				</c:choose>

                <div>
                  <div class="modal-kicker">APPLICANT PROFILE</div>
                  <h2><c:out value="${app.userNickname}" /></h2>

                  <div class="modal-tags">
                    <span class="tier-badge tier-${app.userTierClass}">
                      <c:out value="${app.userTierLabel}" />
                    </span>
                    <span class="position-tag">${app.primaryPositionLabel}</span>
                    <span class="user-state-badge ${app.userStatusClass}">
                      <c:out value="${app.userStatusLabel}" />
                    </span>
                  </div>
                </div>
              </div>

              <div class="modal-info-grid">
                <div>
                  <span>신청 상태</span>
                  <strong><c:out value="${app.statusLabel}" /></strong>
                </div>

                <div>
                  <span>신청일</span>
                  <strong>
                    <fmt:formatDate value="${app.requestedAt}" pattern="yyyy.MM.dd HH:mm" />
                  </strong>
                </div>

                <div>
                  <span>현재 소속</span>
                  <strong>
                    <c:choose>
                      <c:when test="${app.alreadyInClub}">
                        <c:out value="${app.currentClubName}" />
                      </c:when>
                      <c:otherwise>무소속</c:otherwise>
                    </c:choose>
                  </strong>
                </div>

                <div>
                  <span>처리일</span>
                  <strong>
                    <c:choose>
                      <c:when test="${not empty app.processedAt}">
                        <fmt:formatDate value="${app.processedAt}" pattern="yyyy.MM.dd HH:mm" />
                      </c:when>
                      <c:otherwise>처리 전</c:otherwise>
                    </c:choose>
                  </strong>
                </div>
              </div>
              
                            <%-- 신청자 누적 경기 스탯 --%>
              <div class="modal-stat-section">
                <div class="modal-section-title">PLAYER STATS</div>

                <div class="modal-stat-grid">
                  <div class="modal-stat-card">
                    <strong>${app.playedCount}</strong>
                    <span>경기</span>
                  </div>

                  <div class="modal-stat-card win">
                    <strong>${app.winCount}</strong>
                    <span>승</span>
                  </div>

                  <div class="modal-stat-card draw">
                    <strong>${app.drawCount}</strong>
                    <span>무</span>
                  </div>

                  <div class="modal-stat-card lose">
                    <strong>${app.loseCount}</strong>
                    <span>패</span>
                  </div>

                  <div class="modal-stat-card rate">
                    <strong>${app.winRate}%</strong>
                    <span>승률</span>
                  </div>

                  <div class="modal-stat-card goal">
                    <strong>${app.goalCount}</strong>
                    <span>골</span>
                  </div>

                  <div class="modal-stat-card assist">
                    <strong>${app.assistCount}</strong>
                    <span>어시</span>
                  </div>
				<br>
                  <div class="modal-stat-card mom">
                    <strong>${app.momCount}</strong>
                    <span>MOM</span>
                  </div>

                  <div class="modal-stat-card manner">
                    <strong>${app.mannerScore}</strong>
                    <span>매너</span>
                  </div>

                  <div class="modal-stat-card card-yellow">
                    <strong>${app.yellowCards}</strong>
                    <span>경고</span>
                  </div>

                  <div class="modal-stat-card card-red">
                    <strong>${app.redCards}</strong>
                    <span>퇴장</span>
                  </div>
                </div>
              </div>

              <div class="modal-message">
                <span>신청 메시지</span>

                <c:choose>
                  <c:when test="${not empty app.requestMessage}">
                    <p><c:out value="${app.requestMessage}" /></p>
                  </c:when>

                  <c:otherwise>
                    <p class="muted">작성한 자기소개 또는 가입 사유가 없습니다.</p>
                  </c:otherwise>
                </c:choose>
              </div>

              <c:if test="${app.approvalBlocked}">
                <div class="modal-warning">
                  <strong>승인 제한</strong>
                  <p><c:out value="${app.approvalBlockReason}" /></p>
                </div>
              </c:if>
            </div>
          </div>
        </c:forEach>

      </section>

      <c:if test="${totalPages > 1}">
        <nav class="manage-pagination" aria-label="페이지 이동">

          <c:if test="${currentPage > 1}">
            <c:url var="prevUrl" value="/user/team/applications/manage.do">
              <c:param name="status" value="${selectedStatus}" />
              <c:if test="${not empty keyword}">
                <c:param name="keyword" value="${keyword}" />
              </c:if>
              <c:param name="page" value="${currentPage - 1}" />
            </c:url>

            <a class="page-btn" href="${prevUrl}">‹</a>
          </c:if>

          <c:forEach var="p" begin="${startPage}" end="${endPage}">
            <c:url var="pageUrl" value="/user/team/applications/manage.do">
              <c:param name="status" value="${selectedStatus}" />
              <c:if test="${not empty keyword}">
                <c:param name="keyword" value="${keyword}" />
              </c:if>
              <c:param name="page" value="${p}" />
            </c:url>

            <a class="page-btn ${p == currentPage ? 'on' : ''}" href="${pageUrl}">
              ${p}
            </a>
          </c:forEach>

          <c:if test="${currentPage < totalPages}">
            <c:url var="nextUrl" value="/user/team/applications/manage.do">
              <c:param name="status" value="${selectedStatus}" />
              <c:if test="${not empty keyword}">
                <c:param name="keyword" value="${keyword}" />
              </c:if>
              <c:param name="page" value="${currentPage + 1}" />
            </c:url>

            <a class="page-btn" href="${nextUrl}">›</a>
          </c:if>

        </nav>
      </c:if>
    </c:otherwise>
  </c:choose>

</div>

<script>
function openApplicantModal(id) {
  var modal = document.getElementById(id);

  if (!modal) {
    return;
  }

  modal.classList.add('open');
  modal.setAttribute('aria-hidden', 'false');
  document.body.classList.add('modal-open');
}

function closeApplicantModal(id) {
  var modal = document.getElementById(id);

  if (!modal) {
    return;
  }

  modal.classList.remove('open');
  modal.setAttribute('aria-hidden', 'true');
  document.body.classList.remove('modal-open');
}

document.addEventListener('keydown', function(event) {
  if (event.key !== 'Escape') {
    return;
  }

  var opened = document.querySelector('.applicant-modal.open');

  if (opened) {
    opened.classList.remove('open');
    opened.setAttribute('aria-hidden', 'true');
    document.body.classList.remove('modal-open');
  }
});
</script>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>