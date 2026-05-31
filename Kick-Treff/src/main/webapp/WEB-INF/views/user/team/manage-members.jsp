<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<c:set var="pageTitle" value="클럽 선수 관리" />
<c:set var="activeNav" value="team" />
<c:set var="useSidebar" value="user" />
<c:set var="activeSide" value="club-info" />
<c:set var="pageCss" value="team-member-manage.css?v=2" />
<c:set var="ctx" value="${pageContext.request.contextPath}" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="member-manage-page">

<c:set var="returnClubNum" value="${param.club_num}" />

<c:if test="${empty returnClubNum and not empty clubNum}">
  <c:set var="returnClubNum" value="${clubNum}" />
</c:if>

<c:if test="${empty returnClubNum and not empty club}">
  <c:set var="returnClubNum" value="${club.clubNum}" />
</c:if>

<c:if test="${empty returnClubNum and not empty myClub}">
  <c:set var="returnClubNum" value="${myClub.clubNum}" />
</c:if>

<c:url var="clubDetailBackUrl" value="/user/team/detail.do">
  <c:if test="${not empty returnClubNum}">
    <c:param name="club_num" value="${returnClubNum}" />
  </c:if>
</c:url>

<div class="member-top-actions">
  <a class="member-back-btn member-back-btn-top" href="${clubDetailBackUrl}">
    <span class="member-back-icon">←</span>
    <span>이전으로</span>
  </a>
</div>

  <section class="member-manage-hero">
    <div class="member-hero-main">
      <div class="member-kicker">LEADER · SQUAD MANAGEMENT</div>

      <h1>클럽 선수 관리</h1>

      <p>
        <c:choose>
          <c:when test="${not empty clubName}">
            <strong><c:out value="${clubName}" /></strong> 소속 선수를 관리합니다.
          </c:when>
          <c:otherwise>
            소속 선수를 관리합니다.
          </c:otherwise>
        </c:choose>
        활동중인 선수, 탈퇴 이력, 강퇴 이력을 확인하고 일반 팀원을 방출할 수 있습니다.
      </p>
    </div>

	<div class="member-summary">
	  <div class="summary-box primary">
	    <span>전체 선수</span>
	    <strong>${allCount}</strong>
	  </div>
	
	  <div class="summary-box">
	    <span>활동중</span>
	    <strong>${activeCount}</strong>
	  </div>
	
	  <div class="summary-box danger">
	    <span>강퇴 이력</span>
	    <strong>${kickedCount}</strong>
	  </div>
	</div>
  </section>

  <c:if test="${not empty param.result}">
    <section class="member-alert-wrap">
      <c:choose>
        <c:when test="${param.result eq 'kickSuccess'}">
          <div class="member-alert success">
            <span>✓</span>
            <p>선수를 강퇴했습니다. 해당 선수는 이 클럽에 재가입할 수 없습니다.</p>
          </div>
        </c:when>

        <c:when test="${param.result eq 'methodNotAllowed'}">
          <div class="member-alert danger">
            <span>!</span>
            <p>올바르지 않은 요청 방식입니다.</p>
          </div>
        </c:when>

        <c:when test="${param.result eq 'clubNotFound'}">
          <div class="member-alert danger">
            <span>!</span>
            <p>관리할 클럽을 찾을 수 없습니다.</p>
          </div>
        </c:when>

        <c:when test="${param.result eq 'invalidRequest'}">
          <div class="member-alert danger">
            <span>!</span>
            <p>잘못된 요청입니다.</p>
          </div>
        </c:when>

        <c:when test="${param.result eq 'notLeader'}">
          <div class="member-alert danger">
            <span>!</span>
            <p>클럽장만 선수 관리를 처리할 수 있습니다.</p>
          </div>
        </c:when>

        <c:when test="${param.result eq 'cannotKickSelf'}">
          <div class="member-alert warning">
            <span>!</span>
            <p>본인은 강퇴할 수 없습니다.</p>
          </div>
        </c:when>

        <c:when test="${param.result eq 'memberNotFound'}">
          <div class="member-alert danger">
            <span>!</span>
            <p>대상 선수를 찾을 수 없습니다.</p>
          </div>
        </c:when>

        <c:when test="${param.result eq 'memberNotActive'}">
          <div class="member-alert warning">
            <span>!</span>
            <p>이미 활동중이 아닌 선수입니다.</p>
          </div>
        </c:when>

        <c:when test="${param.result eq 'cannotKickLeader'}">
          <div class="member-alert warning">
            <span>!</span>
            <p>팀장은 강퇴할 수 없습니다. 팀장 권한 양도 기능을 사용해야 합니다.</p>
          </div>
        </c:when>

        <c:when test="${param.result eq 'kickReasonTooLong'}">
          <div class="member-alert warning">
            <span>!</span>
            <p>강퇴 사유는 200자 이하로 입력해야 합니다.</p>
          </div>
        </c:when>

        <c:when test="${param.result eq 'kickFailed'}">
          <div class="member-alert danger">
            <span>!</span>
            <p>강퇴 처리 중 오류가 발생했습니다.</p>
          </div>
        </c:when>
      </c:choose>
    </section>
  </c:if>

  <section class="member-toolbar">

	<div class="member-status-tabs" aria-label="선수 상태 필터">
	
	  <c:url var="allUrl" value="/user/team/members.do">
	    <c:param name="status" value="0" />
	    <c:if test="${not empty keyword}">
	      <c:param name="keyword" value="${keyword}" />
	    </c:if>
	  </c:url>
	  <a class="member-status-tab ${selectedStatus == 0 ? 'on' : ''}" href="${allUrl}">
	    전체 <span>${allCount}</span>
	  </a>
	
	  <c:url var="activeUrl" value="/user/team/members.do">
	    <c:param name="status" value="1" />
	    <c:if test="${not empty keyword}">
	      <c:param name="keyword" value="${keyword}" />
	    </c:if>
	  </c:url>
	  <a class="member-status-tab active ${selectedStatus == 1 ? 'on' : ''}" href="${activeUrl}">
	    활동중 <span>${activeCount}</span>
	  </a>
	
	  <c:url var="leftUrl" value="/user/team/members.do">
	    <c:param name="status" value="2" />
	    <c:if test="${not empty keyword}">
	      <c:param name="keyword" value="${keyword}" />
	    </c:if>
	  </c:url>
	  <a class="member-status-tab left ${selectedStatus == 2 ? 'on' : ''}" href="${leftUrl}">
	    탈퇴 <span>${leftCount}</span>
	  </a>
	
	  <c:url var="kickedUrl" value="/user/team/members.do">
	    <c:param name="status" value="3" />
	    <c:if test="${not empty keyword}">
	      <c:param name="keyword" value="${keyword}" />
	    </c:if>
	  </c:url>
	  <a class="member-status-tab kicked ${selectedStatus == 3 ? 'on' : ''}" href="${kickedUrl}">
	    강퇴 <span>${kickedCount}</span>
	  </a>
	
	</div>

    <form class="member-search" method="get" action="${ctx}/user/team/members.do">
      <input type="hidden" name="status" value="${selectedStatus}">

      <input type="text"
             name="keyword"
             value="${fn:escapeXml(keyword)}"
             maxlength="50"
             placeholder="닉네임 / 아이디 / 이름 검색">

      <button type="submit" class="member-local-btn ghost">검색</button>

      <c:if test="${not empty keyword}">
        <c:url var="resetUrl" value="/user/team/members.do">
          <c:param name="status" value="${selectedStatus}" />
        </c:url>
        <a class="member-local-btn ghost" href="${resetUrl}">초기화</a>
      </c:if>
    </form>

  </section>

  <div class="member-result-line">
    <span>
      현재 조건
      <strong>${totalCount}</strong>명
    </span>

    <c:if test="${not empty keyword}">
      <span class="member-chip">
        검색어:
        <c:out value="${keyword}" />
      </span>
    </c:if>

    <c:if test="${selectedStatus == 1}">
      <span class="member-chip accent">활동중 선수만 표시 중</span>
    </c:if>
  </div>

  <c:choose>
    <c:when test="${empty memberList}">
      <section class="member-empty">
        <div class="empty-mark">⚽</div>

        <c:choose>
          <c:when test="${selectedStatus == 1}">
            <h2>활동중인 선수가 없습니다</h2>
            <p>가입 신청을 승인하면 이 화면에서 선수를 관리할 수 있습니다.</p>
          </c:when>

          <c:otherwise>
            <h2>선수 내역이 없습니다</h2>
            <p>현재 필터 조건에 맞는 선수 내역이 없습니다.</p>
          </c:otherwise>
        </c:choose>

        <a class="member-local-btn accent" href="${ctx}/user/team/applications/manage.do">
          가입 신청 관리로 이동
        </a>
      </section>
    </c:when>

    <c:otherwise>
      <section class="member-list">

        <c:forEach var="member" items="${memberList}">
          <article class="member-card status-${member.memberStatusClass} role-${member.memberRoleClass}">

            <div class="member-profile">
              <button type="button"
                      class="member-avatar-btn"
                      onclick="openMemberModal('member-modal-${member.userNum}')"
                      aria-label="선수 프로필 보기">

                <c:choose>
				  <c:when test="${not empty member.profileImage}">
				
				    <c:choose>
				      <%-- 외부 URL --%>
				      <c:when test="${fn:startsWith(member.profileImage, 'http://') or fn:startsWith(member.profileImage, 'https://')}">
				        <c:set var="memberProfileSrc" value="${member.profileImage}" />
				      </c:when>
				
				      <%-- /upload/a.png, /uploads/profile/a.png --%>
				      <c:when test="${fn:startsWith(member.profileImage, '/')}">
				        <c:set var="memberProfileSrc" value="${ctx}${member.profileImage}" />
				      </c:when>
				
				      <%-- upload/a.png, uploads/profile/a.png --%>
				      <c:when test="${fn:startsWith(member.profileImage, 'upload/') or fn:startsWith(member.profileImage, 'uploads/')}">
				        <c:set var="memberProfileSrc" value="${ctx}/${member.profileImage}" />
				      </c:when>
				
				      <%-- 파일명만 있는 경우 --%>
				      <c:otherwise>
				        <c:set var="memberProfileSrc" value="${ctx}/upload/${member.profileImage}" />
				      </c:otherwise>
				    </c:choose>
				
				    <img class="member-avatar"
				         src="${memberProfileSrc}"
				         alt="${fn:escapeXml(member.nickname)} 프로필"
				         onerror="this.style.display='none';">
				
				  </c:when>
				
				  <c:otherwise>
				    <span class="member-avatar fallback">
				      <c:out value="${fn:substring(member.nickname, 0, 1)}" />
				    </span>
				  </c:otherwise>
				</c:choose>
              </button>

              <button type="button"
                      class="profile-open-btn"
                      onclick="openMemberModal('member-modal-${member.userNum}')">
                프로필 보기
              </button>
            </div>

            <div class="member-card-main">

              <div class="member-card-head">
                <div class="member-title-area">

                  <div class="member-name-row">
                    <button type="button"
                            class="member-name"
                            onclick="openMemberModal('member-modal-${member.userNum}')">
                      <c:out value="${member.nickname}" />
                    </button>

                    <span class="role-badge ${member.memberRoleClass}">
                      <c:out value="${member.memberRoleLabel}" />
                    </span>

                    <span class="member-state-badge ${member.memberStatusClass}">
                      <span class="state-dot"></span>
                      <c:out value="${member.memberStatusLabel}" />
                    </span>

                    <span class="user-state-badge ${member.userStatusClass}">
                      <c:out value="${member.userStatusLabel}" />
                    </span>

                    <c:if test="${member.me}">
                      <span class="me-badge">나</span>
                    </c:if>
                  </div>

                  <div class="member-meta">
                    <span>
                      ID
                      <strong><c:out value="${member.loginId}" /></strong>
                    </span>

                    <span>
                      포지션
                      <strong class="position-text position-${member.primaryPositionClass}">
                        ${member.primaryPositionLabel}
                      </strong>
                    </span>

                    <span class="tier-badge tier-${member.userTierClass}">
                      <c:out value="${member.userTierLabel}" />
                    </span>

                    <span>
                      가입일
                      <fmt:formatDate value="${member.joinedAt}" pattern="yyyy.MM.dd" />
                    </span>
                  </div>
                </div>

                <div class="member-card-actions">
                  <c:choose>
                    <c:when test="${member.kickable}">
                      <button type="button"
                              class="member-local-btn danger"
                              onclick="toggleKickForm('kick-form-${member.userNum}')">
                        강퇴
                      </button>
                    </c:when>

                    <c:when test="${member.me}">
                      <button type="button" class="member-local-btn disabled" disabled>
                        본인
                      </button>
                    </c:when>

                    <c:when test="${member.leader}">
                      <button type="button" class="member-local-btn disabled" disabled>
                        팀장
                      </button>
                    </c:when>

                    <c:otherwise>
                      <button type="button" class="member-local-btn disabled" disabled>
                        관리 불가
                      </button>
                    </c:otherwise>
                  </c:choose>
                </div>
              </div>

              <div class="member-stat-grid">
                <div class="member-stat-box">
                  <span>경기</span>
                  <strong>${member.matchCount}</strong>
                </div>

                <div class="member-stat-box">
                  <span>골</span>
                  <strong class="green">${member.goalCount}</strong>
                </div>

                <div class="member-stat-box">
                  <span>어시</span>
                  <strong>${member.assistCount}</strong>
                </div>

                <div class="member-stat-box">
                  <span>MOM</span>
                  <strong class="amber">${member.momCount}</strong>
                </div>
              </div>

              <c:if test="${member.kicked}">
                <div class="member-warning-box danger">
                  <strong>강퇴 이력</strong>
                  <p>이 선수는 해당 클럽에서 강퇴 처리되어 재가입이 제한됩니다.</p>
                </div>
              </c:if>

              <c:if test="${member.left}">
                <div class="member-warning-box muted">
                  <strong>탈퇴 이력</strong>
                  <p>이 선수는 현재 활동중인 팀원이 아닙니다.</p>
                </div>
              </c:if>

              <c:if test="${member.kickable}">
                <form id="kick-form-${member.userNum}"
                      class="kick-inline-form"
                      method="post"
                      action="${ctx}/user/team/members/kick.do"
                      onsubmit="return confirmKickMember('${fn:escapeXml(member.nickname)}');">

                  <input type="hidden" name="clubNum" value="${clubNum}">
                  <input type="hidden" name="targetUserNum" value="${member.userNum}">
                  <input type="hidden" name="status" value="${selectedStatus}">
                  <input type="hidden" name="page" value="${currentPage}">

                  <c:if test="${not empty keyword}">
                    <input type="hidden" name="keyword" value="${fn:escapeXml(keyword)}">
                  </c:if>

                  <div class="kick-form-guide">
                    <strong>강퇴 처리</strong>
                    <p>
                      방출된 선수는 이 클럽에 영구히 재가입할 수 없습니다.
                      사유는 내부 확인용이며, 선수에게는 일반 방출 안내만 발송됩니다.
                    </p>
                  </div>

                  <div class="kick-form-row">
                    <input type="text"
                           name="kickReason"
                           maxlength="200"
                           placeholder="강퇴 사유 입력 선택, 최대 200자">

                    <button type="submit" class="member-local-btn danger">
                      강퇴 확정
                    </button>
                  </div>
                </form>
              </c:if>

            </div>
          </article>

          <div class="member-modal" id="member-modal-${member.userNum}" aria-hidden="true">
            <div class="member-modal-backdrop"
                 onclick="closeMemberModal('member-modal-${member.userNum}')"></div>

            <div class="member-modal-panel" role="dialog" aria-modal="true">
              <button type="button"
                      class="modal-close"
                      onclick="closeMemberModal('member-modal-${member.userNum}')"
                      aria-label="닫기">
                ×
              </button>

              <div class="modal-profile-head">
                <c:choose>
				  <c:when test="${not empty member.profileImage}">
				
				    <c:choose>
				      <%-- 외부 URL --%>
				      <c:when test="${fn:startsWith(member.profileImage, 'http://') or fn:startsWith(member.profileImage, 'https://')}">
				        <c:set var="memberModalProfileSrc" value="${member.profileImage}" />
				      </c:when>
				
				      <%-- /upload/a.png, /uploads/profile/a.png --%>
				      <c:when test="${fn:startsWith(member.profileImage, '/')}">
				        <c:set var="memberModalProfileSrc" value="${ctx}${member.profileImage}" />
				      </c:when>
				
				      <%-- upload/a.png, uploads/profile/a.png --%>
				      <c:when test="${fn:startsWith(member.profileImage, 'upload/') or fn:startsWith(member.profileImage, 'uploads/')}">
				        <c:set var="memberModalProfileSrc" value="${ctx}/${member.profileImage}" />
				      </c:when>
				
				      <%-- 파일명만 있는 경우 --%>
				      <c:otherwise>
				        <c:set var="memberModalProfileSrc" value="${ctx}/upload/${member.profileImage}" />
				      </c:otherwise>
				    </c:choose>
				
				    <img class="modal-avatar"
				         src="${memberModalProfileSrc}"
				         alt="${fn:escapeXml(member.nickname)} 프로필"
				         onerror="this.style.display='none';">
				
				  </c:when>
				
				  <c:otherwise>
				    <div class="modal-avatar fallback">
				      <c:out value="${fn:substring(member.nickname, 0, 1)}" />
				    </div>
				  </c:otherwise>
				</c:choose>

                <div>
                  <div class="modal-kicker">SQUAD PLAYER PROFILE</div>

                  <h2><c:out value="${member.nickname}" /></h2>

                  <div class="modal-tags">
                    <span class="role-badge ${member.memberRoleClass}">
                      <c:out value="${member.memberRoleLabel}" />
                    </span>

                    <span class="member-state-badge ${member.memberStatusClass}">
                      <c:out value="${member.memberStatusLabel}" />
                    </span>

                    <span class="tier-badge tier-${member.userTierClass}">
                      <c:out value="${member.userTierLabel}" />
                    </span>

                    <span class="position-tag position-${member.primaryPositionClass}">
                      ${member.primaryPositionLabel}
                    </span>

                    <c:if test="${member.me}">
                      <span class="me-badge">나</span>
                    </c:if>
                  </div>
                </div>
              </div>

              <div class="modal-info-grid">
                <div>
                  <span>아이디</span>
                  <strong><c:out value="${member.loginId}" /></strong>
                </div>

                <div>
                  <span>이름</span>
                  <strong><c:out value="${member.userName}" /></strong>
                </div>

                <div>
                  <span>가입일</span>
                  <strong>
                    <fmt:formatDate value="${member.joinedAt}" pattern="yyyy.MM.dd" />
                  </strong>
                </div>

                <div>
                  <span>계정 상태</span>
                  <strong><c:out value="${member.userStatusLabel}" /></strong>
                </div>
              </div>

              <div class="modal-stat-grid">
                <div>
                  <span>경기</span>
                  <strong>${member.matchCount}</strong>
                </div>

                <div>
                  <span>골</span>
                  <strong class="green">${member.goalCount}</strong>
                </div>

                <div>
                  <span>어시</span>
                  <strong>${member.assistCount}</strong>
                </div>

                <div>
                  <span>MOM</span>
                  <strong class="amber">${member.momCount}</strong>
                </div>
              </div>

              <c:choose>
                <c:when test="${member.kickable}">
                  <div class="modal-warning">
                    <strong>관리 가능 선수</strong>
                    <p>현재 활동중인 일반 팀원입니다. 필요 시 목록에서 강퇴 처리를 진행할 수 있습니다.</p>
                  </div>
                </c:when>

                <c:when test="${member.me}">
                  <div class="modal-warning muted">
                    <strong>본인 계정</strong>
                    <p>클럽장 본인은 선수 관리 화면에서 강퇴할 수 없습니다.</p>
                  </div>
                </c:when>

                <c:when test="${member.leader}">
                  <div class="modal-warning muted">
                    <strong>팀장 계정</strong>
                    <p>팀장 계정은 강퇴 대상이 아닙니다. 권한 변경은 팀장 권한 양도 기능에서 처리해야 합니다.</p>
                  </div>
                </c:when>

                <c:when test="${member.kicked}">
                  <div class="modal-warning danger">
                    <strong>강퇴 이력</strong>
                    <p>이 선수는 강퇴 처리되어 해당 클럽에 재가입할 수 없습니다.</p>
                  </div>
                </c:when>

                <c:when test="${member.left}">
                  <div class="modal-warning muted">
                    <strong>탈퇴 이력</strong>
                    <p>현재 이 선수는 활동중인 팀원이 아닙니다.</p>
                  </div>
                </c:when>
              </c:choose>

            </div>
          </div>
        </c:forEach>

      </section>

      <c:if test="${totalPages > 1}">
        <nav class="member-pagination" aria-label="페이지 이동">

          <c:if test="${currentPage > 1}">
            <c:url var="prevUrl" value="/user/team/members.do">
              <c:param name="status" value="${selectedStatus}" />
              <c:if test="${not empty keyword}">
                <c:param name="keyword" value="${keyword}" />
              </c:if>
              <c:param name="page" value="${currentPage - 1}" />
            </c:url>

            <a class="page-btn" href="${prevUrl}">‹</a>
          </c:if>

          <c:forEach var="p" begin="${startPage}" end="${endPage}">
            <c:url var="pageUrl" value="/user/team/members.do">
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
            <c:url var="nextUrl" value="/user/team/members.do">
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
function openMemberModal(id) {
  var modal = document.getElementById(id);

  if (!modal) {
    return;
  }

  modal.classList.add('open');
  modal.setAttribute('aria-hidden', 'false');
  document.body.classList.add('modal-open');
}

function closeMemberModal(id) {
  var modal = document.getElementById(id);

  if (!modal) {
    return;
  }

  modal.classList.remove('open');
  modal.setAttribute('aria-hidden', 'true');
  document.body.classList.remove('modal-open');
}

function toggleKickForm(id) {
  var form = document.getElementById(id);

  if (!form) {
    return;
  }

  form.classList.toggle('open');
}

function confirmKickMember(nickname) {
  return confirm(
    nickname + ' 선수를 방출하시겠습니까?\n\n' +
    '방출된 선수는 해당 클럽에 영구히 재가입할 수 없습니다.'
  );
}

document.addEventListener('keydown', function(event) {
  if (event.key !== 'Escape') {
    return;
  }

  var opened = document.querySelector('.member-modal.open');

  if (opened) {
    opened.classList.remove('open');
    opened.setAttribute('aria-hidden', 'true');
    document.body.classList.remove('modal-open');
  }
});
</script>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>