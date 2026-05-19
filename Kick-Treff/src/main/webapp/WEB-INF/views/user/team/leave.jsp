<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<c:set var="pageTitle" value="클럽 탈퇴" />
<c:set var="activeNav" value="team" />
<c:set var="useSidebar" value="user" />
<c:set var="activeSide" value="club-leave" />
<c:set var="pageCss" value="team-leave.css" />
<c:set var="ctx" value="${pageContext.request.contextPath}" />

<%@ include file="/WEB-INF/views/common/header_dashboard.jsp" %>

<div class="team-leave-page">

  <section class="leave-hero">
    <div class="leave-hero-main">
      <div class="leave-kicker">CLUB · LEAVE</div>
      <h1>클럽 탈퇴</h1>
      <p>
        클럽 탈퇴 시 팀 내 기록은 보존되며, 현재 소속 상태만 탈퇴 처리됩니다.
        예정된 경기 참석 확정이 있다면 탈퇴와 함께 참석이 자동 취소됩니다.
      </p>
    </div>

    <div class="leave-summary">
      <div class="summary-box primary">
        <span>내 역할</span>
        <strong><c:out value="${leaveInfo.memberRoleLabel}" /></strong>
      </div>

      <div class="summary-box">
        <span>활동 팀원</span>
        <strong>${leaveInfo.activeMemberCount}</strong>
      </div>

      <div class="summary-box danger">
        <span>참석 확정</span>
        <strong>${upcomingMatchCount}</strong>
      </div>
    </div>
  </section>

  <c:if test="${not empty param.result}">
    <section class="leave-alert-wrap">
      <c:choose>
        <c:when test="${param.result eq 'methodNotAllowed'}">
          <div class="leave-alert danger">
            <span>!</span>
            <p>올바르지 않은 요청 방식입니다.</p>
          </div>
        </c:when>

        <c:when test="${param.result eq 'notInClub'}">
          <div class="leave-alert danger">
            <span>!</span>
            <p>현재 소속된 클럽이 없습니다.</p>
          </div>
        </c:when>

        <c:when test="${param.result eq 'notActiveMember'}">
          <div class="leave-alert warning">
            <span>!</span>
            <p>현재 활동중인 클럽원이 아닙니다.</p>
          </div>
        </c:when>

        <c:when test="${param.result eq 'leaderCannotLeave'}">
          <div class="leave-alert warning">
            <span>!</span>
            <p>팀장은 바로 탈퇴할 수 없습니다. 팀장 권한 양도 또는 팀 해체를 먼저 진행해야 합니다.</p>
          </div>
        </c:when>

        <c:when test="${param.result eq 'leaveNotAllowed'}">
          <div class="leave-alert warning">
            <span>!</span>
            <p>일반 팀원만 클럽 탈퇴가 가능합니다.</p>
          </div>
        </c:when>

        <c:when test="${param.result eq 'confirmRequired'}">
          <div class="leave-alert warning">
            <span>!</span>
            <p>탈퇴 확인 체크가 필요합니다.</p>
          </div>
        </c:when>

        <c:when test="${param.result eq 'matchWarningRequired'}">
          <div class="leave-alert warning">
            <span>!</span>
            <p>예정/진행 매치 경고 확인 체크가 필요합니다.</p>
          </div>
        </c:when>

        <c:when test="${param.result eq 'leaveFailed'}">
          <div class="leave-alert danger">
            <span>!</span>
            <p>클럽 탈퇴 처리 중 오류가 발생했습니다.</p>
          </div>
        </c:when>
      </c:choose>
    </section>
  </c:if>

  <section class="leave-content-grid">

    <article class="club-leave-card">
      <div class="club-card-top">
        <div class="club-logo-wrap">
		  <c:choose>
		    <c:when test="${not empty leaveInfo.clubPhoto}">
		
		      <c:choose>
		        <%-- 외부 URL --%>
		        <c:when test="${fn:startsWith(leaveInfo.clubPhoto, 'http://') or fn:startsWith(leaveInfo.clubPhoto, 'https://')}">
		          <c:set var="leaveClubPhotoSrc" value="${leaveInfo.clubPhoto}" />
		        </c:when>
		
		        <%-- /upload/a.png, /uploads/club/a.png --%>
		        <c:when test="${fn:startsWith(leaveInfo.clubPhoto, '/')}">
		          <c:set var="leaveClubPhotoSrc" value="${ctx}${leaveInfo.clubPhoto}" />
		        </c:when>
		
		        <%-- upload/a.png, uploads/club/a.png --%>
		        <c:when test="${fn:startsWith(leaveInfo.clubPhoto, 'upload/') or fn:startsWith(leaveInfo.clubPhoto, 'uploads/')}">
		          <c:set var="leaveClubPhotoSrc" value="${ctx}/${leaveInfo.clubPhoto}" />
		        </c:when>
		
		        <%-- 파일명만 있는 경우 --%>
		        <c:otherwise>
		          <c:set var="leaveClubPhotoSrc" value="${ctx}/upload/${leaveInfo.clubPhoto}" />
		        </c:otherwise>
		      </c:choose>
		
		      <img class="club-logo"
		           src="${leaveClubPhotoSrc}"
		           alt="${fn:escapeXml(leaveInfo.clubName)} 로고"
		           onerror="this.remove();this.parentElement.textContent='⚽';">
		
		    </c:when>
		
		    <c:otherwise>
		      <div class="club-logo fallback">
		        <c:out value="${fn:substring(leaveInfo.clubName, 0, 1)}" />
		      </div>
		    </c:otherwise>
		  </c:choose>
		</div>

        <div class="club-title-area">
          <div class="club-kicker">MY CLUB</div>

          <h2>
            <c:out value="${leaveInfo.clubName}" />
          </h2>

          <div class="club-tags">
            <span class="club-status-badge ${leaveInfo.clubStatusClass}">
              <span class="state-dot"></span>
              <c:out value="${leaveInfo.clubStatusLabel}" />
            </span>

            <span class="member-role-badge ${leaveInfo.memberRoleClass}">
              <c:out value="${leaveInfo.memberRoleLabel}" />
            </span>

            <span class="member-state-badge ${leaveInfo.memberStatusClass}">
              <c:out value="${leaveInfo.memberStatusLabel}" />
            </span>
          </div>
        </div>
      </div>

      <div class="leave-info-grid">
        <div>
          <span>활동 지역</span>
          <strong>
            <c:choose>
              <c:when test="${not empty leaveInfo.clubRegion}">
                <c:out value="${leaveInfo.clubRegion}" />
              </c:when>
              <c:otherwise>지역 미설정</c:otherwise>
            </c:choose>
          </strong>
        </div>

        <div>
          <span>팀장</span>
          <strong>
            <c:choose>
              <c:when test="${not empty leaveInfo.leaderNickname}">
                <c:out value="${leaveInfo.leaderNickname}" />
              </c:when>
              <c:otherwise>팀장 정보 없음</c:otherwise>
            </c:choose>
          </strong>
        </div>

        <div>
          <span>입단일</span>
          <strong>
            <fmt:formatDate value="${leaveInfo.joinedAt}" pattern="yyyy.MM.dd" />
          </strong>
        </div>

        <div>
          <span>활동중 팀원</span>
          <strong>${leaveInfo.activeMemberCount}명</strong>
        </div>
      </div>

      <div class="club-card-actions">
        <a class="leave-local-btn ghost"
           href="${ctx}/com/team/detail.do?club_num=${leaveInfo.clubNum}">
          클럽 상세 보기
        </a>

        <a class="leave-local-btn ghost"
           href="${ctx}/user/dashboard.do">
          대시보드로 이동
        </a>
      </div>
    </article>

    <aside class="leave-guide-card">
      <div class="guide-label">NOTICE</div>
      <h3>탈퇴 전 확인사항</h3>

      <ul class="leave-guide-list">
        <li>클럽 탈퇴 후 팀 내 경기 기록과 스탯은 삭제되지 않습니다.</li>
        <li>탈퇴 처리는 실제 삭제가 아니라 소속 상태를 탈퇴로 변경합니다.</li>
        <li>예정 또는 진행 매치 참석 확정 내역은 자동으로 참석 취소됩니다.</li>
        <li>팀장은 바로 탈퇴할 수 없고, 권한 양도 또는 팀 해체가 필요합니다.</li>
      </ul>

      <div class="guide-warning">
        <strong>주의</strong>
        <p>탈퇴 후 다시 가입하려면 해당 클럽에 가입 신청을 새로 보내야 합니다.</p>
      </div>
    </aside>

  </section>

  <c:choose>
    <c:when test="${not leaveInfo.leaveAllowed}">
      <section class="leave-blocked-card">
        <div class="blocked-icon">!</div>

        <div class="blocked-content">
          <div class="blocked-kicker">LEAVE BLOCKED</div>
          <h2>클럽 탈퇴를 진행할 수 없습니다</h2>
          <p>
            <c:out value="${leaveInfo.leaveBlockReason}" />
          </p>

          <c:if test="${leaveInfo.leader}">
            <div class="leader-action-row">
              <a class="leave-local-btn accent"
                 href="${ctx}/user/team/members.do">
                선수 관리로 이동
              </a>

              <a class="leave-local-btn danger-outline"
                 href="${ctx}/team/disband">
                팀 해체 메뉴로 이동
              </a>
            </div>
          </c:if>
        </div>
      </section>
    </c:when>

    <c:otherwise>

      <c:if test="${leaveInfo.hasUpcomingMatches}">
        <section class="upcoming-warning-section">
          <div class="section-head">
            <div>
              <div class="section-kicker">MATCH WARNING</div>
              <h2>참석 확정된 예정/진행 매치가 있습니다</h2>
            </div>

            <span class="count-badge danger">${upcomingMatchCount}건</span>
          </div>

          <p class="section-desc">
            클럽 탈퇴를 완료하면 아래 매치의 참석 확정 상태가 자동으로 참석 취소 처리됩니다.
            팀 운영에 영향을 줄 수 있으니 반드시 확인해 주세요.
          </p>

          <div class="leave-match-list">
            <c:forEach var="match" items="${upcomingMatchList}">
              <article class="leave-match-card status-${match.matchStatusClass}">
                <div class="match-main">
                  <div class="match-title-row">
                    <h3>
                      <c:choose>
                        <c:when test="${not empty match.matchTitle}">
                          <c:out value="${match.matchTitle}" />
                        </c:when>
                        <c:otherwise>
                          매치 #${match.matchNum}
                        </c:otherwise>
                      </c:choose>
                    </h3>

                    <span class="match-status-badge ${match.matchStatusClass}">
                      <span class="state-dot"></span>
                      <c:out value="${match.matchStatusLabel}" />
                    </span>
                  </div>

                  <div class="match-meta">
                    <span>
                      상대팀
                      <strong>
                        <c:choose>
                          <c:when test="${not empty match.opponentClubName}">
                            <c:out value="${match.opponentClubName}" />
                          </c:when>
                          <c:otherwise>상대팀 미정</c:otherwise>
                        </c:choose>
                      </strong>
                    </span>

                    <span>
                      구장
                      <strong>
                        <c:choose>
                          <c:when test="${not empty match.stadiumName}">
                            <c:out value="${match.stadiumName}" />
                          </c:when>
                          <c:otherwise>구장 미정</c:otherwise>
                        </c:choose>
                      </strong>
                    </span>

                    <span>
                      일정
                      <strong>
                        <c:choose>
                          <c:when test="${not empty match.matchDate}">
                            <fmt:formatDate value="${match.matchDate}" pattern="yyyy.MM.dd" />
                            <c:if test="${not empty match.matchTime}">
                              · <c:out value="${match.matchTime}" />
                            </c:if>
                          </c:when>
                          <c:otherwise>일정 미정</c:otherwise>
                        </c:choose>
                      </strong>
                    </span>
                  </div>

                  <c:if test="${not empty match.stadiumAddress}">
                    <div class="match-address">
                      <c:out value="${match.stadiumAddress}" />
                    </div>
                  </c:if>
                </div>

                <div class="attendance-chip">
                  <c:out value="${match.attendanceStatusLabel}" />
                </div>
              </article>
            </c:forEach>
          </div>
        </section>
      </c:if>

      <section class="leave-submit-card">
        <div class="submit-head">
          <div>
            <div class="section-kicker">FINAL CONFIRM</div>
            <h2>클럽 탈퇴 최종 확인</h2>
          </div>

          <span class="danger-mark">탈퇴</span>
        </div>

        <form method="post"
              action="${ctx}/user/team/leave/submit.do"
              onsubmit="return confirmClubLeave();">

          <div class="confirm-check-list">

            <label class="confirm-check">
              <input type="checkbox"
                     name="confirmLeave"
                     value="Y"
                     onchange="updateLeaveSubmitState()">
              <span>
                <strong>클럽 탈퇴를 진행하겠습니다.</strong>
                <em>팀 내 기록은 보존되며, 내 소속 상태만 탈퇴로 변경됩니다.</em>
              </span>
            </label>

            <c:if test="${leaveInfo.hasUpcomingMatches}">
              <label class="confirm-check warning">
                <input type="checkbox"
                       name="confirmMatches"
                       value="Y"
                       onchange="updateLeaveSubmitState()">
                <span>
                  <strong>예정/진행 매치 참석 취소를 확인했습니다.</strong>
                  <em>${upcomingMatchCount}건의 참석 확정 내역이 자동 취소됩니다.</em>
                </span>
              </label>
            </c:if>

          </div>

          <div class="submit-action-row">
            <a class="leave-local-btn ghost"
               href="${ctx}/com/team/detail.do?club_num=${leaveInfo.clubNum}">
              취소
            </a>

            <button type="submit"
                    id="leaveSubmitButton"
                    class="leave-local-btn danger"
                    disabled>
              클럽 탈퇴하기
            </button>
          </div>
        </form>
      </section>

    </c:otherwise>
  </c:choose>

</div>

<script>
function updateLeaveSubmitState() {
  var button = document.getElementById('leaveSubmitButton');

  if (!button) {
    return;
  }

  var confirmLeave = document.querySelector('input[name="confirmLeave"]');
  var confirmMatches = document.querySelector('input[name="confirmMatches"]');

  var canSubmit = true;

  if (confirmLeave && !confirmLeave.checked) {
    canSubmit = false;
  }

  if (confirmMatches && !confirmMatches.checked) {
    canSubmit = false;
  }

  button.disabled = !canSubmit;
}

function confirmClubLeave() {
  var button = document.getElementById('leaveSubmitButton');

  if (button && button.disabled) {
    alert('탈퇴 확인 항목을 모두 체크해 주세요.');
    return false;
  }

  return confirm(
    '정말 클럽에서 탈퇴하시겠습니까?\n\n' +
    '탈퇴 후 팀 내 기록은 보존되며, 예정/진행 매치 참석 확정은 자동 취소됩니다.'
  );
}

document.addEventListener('DOMContentLoaded', function() {
  updateLeaveSubmitState();
});
</script>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>