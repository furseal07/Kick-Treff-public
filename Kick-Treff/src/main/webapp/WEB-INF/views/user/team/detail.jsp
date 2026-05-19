<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<c:set var="pageTitle"  value="클럽 정보" />
<c:set var="useSidebar" value="user" />
<c:set var="hasSidebar" value="true" />
<c:set var="activeSide" value="team-info" />
<c:set var="pageCss"    value="user-team-detail.css" />

<c:set var="ctx"        value="${pageContext.request.contextPath}" />

<%@ include file="/WEB-INF/views/common/header_dashboard.jsp" %>

<div class="utd-page">

  <section class="utd-hero">
    <div class="utd-hero-bg"></div>

    <div class="utd-logo-wrap">
	  <c:choose>
	    <c:when test="${not empty club.photo}">
	
	      <c:choose>
	        <%-- 외부 URL --%>
	        <c:when test="${fn:startsWith(club.photo, 'http://') or fn:startsWith(club.photo, 'https://')}">
	          <img class="utd-logo-img" src="${club.photo}" alt="클럽 로고"
	               onerror="this.remove();this.parentElement.innerHTML='<div class=&quot;utd-logo-default&quot;>FC</div>';">
	        </c:when>
	
	        <%-- /upload/a.png, /uploads/club/a.png --%>
	        <c:when test="${fn:startsWith(club.photo, '/')}">
	          <img class="utd-logo-img" src="${ctx}${club.photo}" alt="클럽 로고"
	               onerror="this.remove();this.parentElement.innerHTML='<div class=&quot;utd-logo-default&quot;>FC</div>';">
	        </c:when>
	
	        <%-- upload/a.png, uploads/club/a.png --%>
	        <c:when test="${fn:startsWith(club.photo, 'upload/') or fn:startsWith(club.photo, 'uploads/')}">
	          <img class="utd-logo-img" src="${ctx}/${club.photo}" alt="클럽 로고"
	               onerror="this.remove();this.parentElement.innerHTML='<div class=&quot;utd-logo-default&quot;>FC</div>';">
	        </c:when>
	
	        <%-- 파일명만 있는 경우: abc.png --%>
	        <c:otherwise>
	          <img class="utd-logo-img" src="${ctx}/upload/${club.photo}" alt="클럽 로고"
	               onerror="this.remove();this.parentElement.innerHTML='<div class=&quot;utd-logo-default&quot;>FC</div>';">
	        </c:otherwise>
	      </c:choose>
	
	    </c:when>
	    <c:otherwise>
	      <div class="utd-logo-default">
	        <c:choose>
	          <c:when test="${not empty club.name}">
	            <c:out value="${fn:substring(club.name, 0, 1)}" />
	          </c:when>
	          <c:otherwise>FC</c:otherwise>
	        </c:choose>
	      </div>
	    </c:otherwise>
	  </c:choose>
	</div>

    <div class="utd-hero-main">
      <div class="utd-eyebrow">USER DASHBOARD · CLUB PROFILE</div>

      <div class="utd-title-row">
        <h1 class="utd-title"><c:out value="${club.name}" /></h1>

        <c:choose>
          <c:when test="${club.status eq 1}">
            <span class="utd-status open"><span></span>모집중</span>
          </c:when>
          <c:when test="${club.status eq 2}">
            <span class="utd-status closed"><span></span>모집마감</span>
          </c:when>
          <c:otherwise>
            <span class="utd-status off"><span></span>비활성</span>
          </c:otherwise>
        </c:choose>
      </div>

      <div class="utd-meta-line">
        <span>📍 <c:out value="${club.region}" /></span>
        <span>👤 팀장 <c:out value="${club.leaderNickname}" /></span>
        <span>👥 <c:out value="${memberCount}" /> / <c:out value="${club.maxNumber}" />명</span>
        <span>📅 <fmt:formatDate value="${club.createdAt}" pattern="yyyy.MM.dd" /></span>
      </div>

      <p class="utd-desc">
        <c:choose>
          <c:when test="${not empty club.descri}">
            <c:out value="${club.descri}" />
          </c:when>
          <c:otherwise>
            등록된 클럽 소개가 없습니다.
          </c:otherwise>
        </c:choose>
      </p>

      <div class="utd-actions">
      	<c:choose>
		  <c:when test="${isCaptain}">
			  <a class="utd-btn primary"
			     href="${ctx}/user/team/board/list.do?club_num=${club.clubNum}">
			    클럽 게시판
			  </a>
			
			  <a class="utd-btn ghost"
			     href="${ctx}/user/team/manage.do?club_num=${club.clubNum}">
			    클럽 관리
			  </a>
			
			  <a class="utd-btn amber"
			     href="${ctx}/user/team/transferForm.do?club_num=${club.clubNum}">
			    팀장 양도
			  </a>
			
			  <a class="utd-btn ghost"
			     href="${ctx}/user/team/updateForm.do?club_num=${club.clubNum}">
			    정보 수정
			  </a>
			
			  <a class="utd-btn danger"
			     href="${ctx}/user/team/disbandForm.do?club_num=${club.clubNum}">
			    클럽 해체
			  </a>
			</c:when>
		
		    <%-- 내 소속팀 --%>
		    <c:when test="${isMyClub}">
			  <a class="utd-btn primary"
			     href="${ctx}/user/team/board/list.do?club_num=${club.clubNum}">
			    클럽 게시판
			  </a>
			
			  <a class="utd-btn ghost"
			     href="${ctx}/user/dashboard.do">
			    내 대시보드
			  </a>
			</c:when>
		
		    <%-- 이미 다른 팀 소속 --%>
		    <c:when test="${not empty myClub}">
		      <a class="utd-btn ghost" href="${ctx}/user/team/list.do">클럽 찾기</a>	
		      <button type="button" class="utd-btn disabled" disabled>
		        이미 소속팀이 있습니다
		      </button>
		    </c:when>
		
		    <%-- 모집마감 --%>
		    <c:when test="${club.status ne 1}">
		      <a class="utd-btn ghost" href="${ctx}/user/team/list.do">클럽 찾기</a>
		      <button type="button" class="utd-btn disabled" disabled>
		        모집마감
		      </button>
		    </c:when>
		
		    <%-- 이미 신청중 --%>
		    <c:when test="${joinRequestStatus eq 1}">
		      <a class="utd-btn ghost" href="${ctx}/user/team/list.do">클럽 찾기</a>
		      <button type="button" class="utd-btn disabled" disabled>
		        신청 대기중
		      </button>
		    </c:when>
		
		    <%-- 신청 가능 --%>
		    <c:otherwise>
		      <a class="utd-btn ghost" href="${ctx}/user/team/list.do">클럽 찾기</a>
		      <button type="button"
		              class="utd-btn primary"
		              onclick="openJoinRequestModal()">
		        가입 신청
		      </button>
		    </c:otherwise>
		  </c:choose>
      </div>
    </div>

    <div class="utd-hero-stats">
      <div class="utd-hero-stat">
        <div class="val"><c:out value="${clubStat.win}" /></div>
        <div class="lbl">WIN</div>
      </div>
      <div class="utd-hero-stat">
        <div class="val"><c:out value="${clubStat.draw}" /></div>
        <div class="lbl">DRAW</div>
      </div>
      <div class="utd-hero-stat">
        <div class="val"><c:out value="${clubStat.loss}" /></div>
        <div class="lbl">LOSE</div>
      </div>
      <div class="utd-hero-stat highlight">
        <div class="val"><c:out value="${clubStat.rate}" />%</div>
        <div class="lbl">RATE</div>
      </div>
    </div>
  </section>

  <div class="utd-grid">

    <main class="utd-main">

      <section class="utd-panel">
        <div class="utd-panel-head">
          <h2>CLUB SUMMARY</h2>
          <span>OVERVIEW</span>
        </div>

        <div class="utd-summary-grid">
          <div class="utd-summary-card">
            <div class="ico">🏅</div>
            <div class="txt">
              <div class="k">TEAM SCORE</div>
              <div class="v"><fmt:formatNumber value="${club.tierScore}" /></div>
            </div>
          </div>

          <div class="utd-summary-card">
            <div class="ico">👥</div>
            <div class="txt">
              <div class="k">MEMBERS</div>
              <div class="v"><c:out value="${memberCount}" /> / <c:out value="${club.maxNumber}" /></div>
            </div>
          </div>

          <div class="utd-summary-card">
            <div class="ico">📍</div>
            <div class="txt">
              <div class="k">REGION</div>
              <div class="v small"><c:out value="${club.region}" /></div>
            </div>
          </div>

          <div class="utd-summary-card">
            <div class="ico">📅</div>
            <div class="txt">
              <div class="k">CREATED</div>
              <div class="v small"><fmt:formatDate value="${club.createdAt}" pattern="yyyy.MM.dd" /></div>
            </div>
          </div>
        </div>
      </section>

      <section class="utd-panel">
        <div class="utd-panel-head">
          <h2>CLUB RECORD</h2>
          <span>COMPLETED MATCHES</span>
        </div>

        <div class="utd-record-box">
          <div class="utd-record-item win">
            <div class="num"><c:out value="${clubStat.win}" /></div>
            <div class="label">승</div>
          </div>
          <div class="utd-record-item draw">
            <div class="num"><c:out value="${clubStat.draw}" /></div>
            <div class="label">무</div>
          </div>
          <div class="utd-record-item lose">
            <div class="num"><c:out value="${clubStat.loss}" /></div>
            <div class="label">패</div>
          </div>
          <div class="utd-record-item rate">
            <div class="num"><c:out value="${clubStat.rate}" />%</div>
            <div class="label">승률</div>
          </div>
        </div>
      </section>

      <section class="utd-panel">
        <div class="utd-panel-head">
          <h2>MEMBERS</h2>
          <span><c:out value="${memberCount}" /> ACTIVE</span>
        </div>

        <c:choose>
          <c:when test="${empty club.memberList}">
            <div class="utd-empty">등록된 멤버 정보가 없습니다.</div>
          </c:when>
          <c:otherwise>
            <div class="utd-members">
              <c:forEach var="m" items="${club.memberList}">
                <div class="utd-member">
                  <div class="utd-member-avatar">
					  <c:choose>
					    <c:when test="${not empty m.profileImage}">
					
					      <c:choose>
					        <%-- 외부 URL --%>
					        <c:when test="${fn:startsWith(m.profileImage, 'http://') or fn:startsWith(m.profileImage, 'https://')}">
					          <img src="${m.profileImage}" alt="프로필"
					               onerror="this.remove();this.parentElement.innerHTML='<span>${fn:substring(m.nickname, 0, 1)}</span>';">
					        </c:when>
					
					        <%-- /upload/a.png, /uploads/profile/a.png --%>
					        <c:when test="${fn:startsWith(m.profileImage, '/')}">
					          <img src="${ctx}${m.profileImage}" alt="프로필"
					               onerror="this.remove();this.parentElement.innerHTML='<span>${fn:substring(m.nickname, 0, 1)}</span>';">
					        </c:when>
					
					        <%-- upload/a.png, uploads/profile/a.png --%>
					        <c:when test="${fn:startsWith(m.profileImage, 'upload/') or fn:startsWith(m.profileImage, 'uploads/')}">
					          <img src="${ctx}/${m.profileImage}" alt="프로필"
					               onerror="this.remove();this.parentElement.innerHTML='<span>${fn:substring(m.nickname, 0, 1)}</span>';">
					        </c:when>
					
					        <%-- 파일명만 있는 경우: abc.png --%>
					        <c:otherwise>
					          <img src="${ctx}/upload/${m.profileImage}" alt="프로필"
					               onerror="this.remove();this.parentElement.innerHTML='<span>${fn:substring(m.nickname, 0, 1)}</span>';">
					        </c:otherwise>
					      </c:choose>
					
					    </c:when>
					    <c:otherwise>
					      <span><c:out value="${fn:substring(m.nickname, 0, 1)}" /></span>
					    </c:otherwise>
					  </c:choose>
					</div>
                  <div class="utd-member-info">
                    <div class="name"><c:out value="${m.nickname}" /></div>
                    <div class="role">
                      <c:choose>
                        <c:when test="${m.role eq 2}">CAPTAIN</c:when>
                        <c:otherwise>MEMBER</c:otherwise>
                      </c:choose>
                    </div>
                  </div>
                </div>
              </c:forEach>
            </div>
          </c:otherwise>
        </c:choose>
      </section>

    </main>

    <aside class="utd-side">
      <section class="utd-side-card">
        <h3>가입 안내</h3>

        <c:choose>
          <c:when test="${canApply}">
            <p>현재 클럽 가입 신청이 가능합니다. 신청 후 클럽장의 승인 여부를 기다려주세요.</p>
            <button type="button" class="utd-side-btn" onclick="applyClub(${club.clubNum})">가입 신청</button>
          </c:when>
          <c:when test="${isMyClub}">
            <p>현재 이 클럽에 소속되어 있습니다. 대시보드에서 내 활동과 일정을 확인할 수 있습니다.</p>
            <a class="utd-side-btn" href="${ctx}/user/dashboard.do">대시보드 이동</a>
          </c:when>
          <c:when test="${not empty myClub}">
            <p>이미 다른 클럽에 소속되어 있어 추가 가입 신청을 할 수 없습니다.</p>
            <a class="utd-side-btn ghost" href="${ctx}/user/team/detail.do">내 클럽 보기</a>
          </c:when>
          <c:otherwise>
            <p>이 클럽은 현재 가입 신청을 받고 있지 않습니다.</p>
          </c:otherwise>
        </c:choose>
      </section>

      <section class="utd-side-card">
        <h3>클럽 정보</h3>
        <div class="utd-info-list">
          <div><span>클럽 번호</span><strong>#<c:out value="${club.clubNum}" /></strong></div>
          <div><span>활동 지역</span><strong><c:out value="${club.region}" /></strong></div>
          <div><span>팀원 수</span><strong><c:out value="${memberCount}" />명</strong></div>
          <div><span>최대 인원</span><strong><c:out value="${club.maxNumber}" />명</strong></div>
          <div><span>모집 상태</span><strong><c:out value="${club.status eq 1 ? '모집중' : '모집마감'}" /></strong></div>
        </div>
      </section>

      <section class="utd-side-card">
		  <h3>빠른 이동</h3>
		  <div class="utd-quick">
		    <c:if test="${isMyClub or isCaptain}">
		      <a href="${ctx}/user/team/board/list.do?club_num=${club.clubNum}">
		        클럽 게시판
		      </a>
		    </c:if>
		
		    <a href="${ctx}/user/team/list.do">클럽 찾기</a>
		    <a href="${ctx}/user/dashboard.do">내 대시보드</a>
		    <a href="${ctx}/com/match/list.do">매치 찾기</a>
		  </div>
		</section>
    </aside>

  </div>
</div>
<%-- 가입 신청 모달 --%>
<div class="join-modal" id="joinRequestModal" style="display:none;">
  <div class="join-modal-dim" onclick="closeJoinRequestModal()"></div>

  <div class="join-modal-box">
    <div class="join-modal-head">
      <div>
        <div class="join-modal-kicker">CLUB JOIN REQUEST</div>
        <h3>가입 신청</h3>
      </div>

      <button type="button"
              class="join-modal-close"
              onclick="closeJoinRequestModal()">×</button>
    </div>

    <form id="joinRequestForm"
          method="post"
          action="${ctx}/user/team/apply.do">

      <input type="hidden"
             name="club_num"
             id="joinClubNum"
             value="${club.clubNum}">

      <input type="hidden"
             name="returnUrl"
             value="${ctx}/user/team/detail.do?club_num=${club.clubNum}">

      <label class="join-label">
        가입 신청 메시지 <span>선택 · 최대 200자</span>
      </label>

      <textarea class="join-textarea"
                name="requestMessage"
                maxlength="200"
                placeholder="팀장에게 전달할 간단한 자기소개나 가입 사유를 입력하세요."></textarea>

      <div class="join-actions">
        <button type="button"
                class="join-btn ghost"
                onclick="closeJoinRequestModal()">취소</button>

        <button type="submit"
                class="join-btn primary">신청하기</button>
      </div>
    </form>
  </div>
</div>

<script>
function applyClub(clubNum) {
  document.getElementById('joinClubNum').value = clubNum;
  openJoinRequestModal();
}

function openJoinRequestModal() {
  document.getElementById('joinRequestModal').style.display = 'block';
}

function closeJoinRequestModal() {
  document.getElementById('joinRequestModal').style.display = 'none';
}
</script>



