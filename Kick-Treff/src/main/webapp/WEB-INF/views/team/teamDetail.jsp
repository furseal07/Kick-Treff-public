<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"  uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<%--
  ════════════════════════════════════════════════════════════════
   TEAM-DETAIL · teamDetail.jsp
   클럽 정보 상세 페이지
   URL: /com/team/detail.do?club_num=N

   request attributes:
     - club     : ClubVO
     - myClub   : ClubVO|null
     - loggedIn : boolean
     - isMyClub : boolean
     - isLeader : boolean
     - canJoin  : boolean
  ════════════════════════════════════════════════════════════════
--%>
<c:set var="pageTitle" value="클럽 정보" />
<c:set var="activeNav" value="team" />
<c:set var="pageCss"   value="team-detail.css" />
<c:set var="ctx" value="${pageContext.request.contextPath}" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="td-page">

  <%-- 상단 이동 --%>
  <div class="td-topnav">
    <div class="td-route">TEAM · DETAIL</div>
  </div>

  <%-- 히어로 --%>
  <section class="td-hero">
    <div class="td-hero-bg"></div>

    <div class="td-logo-wrap">
      <div class="td-logo">
		  <c:choose>
		    <c:when test="${not empty club.photo}">
		
		      <c:choose>
		        <%-- 외부 URL --%>
		        <c:when test="${fn:startsWith(club.photo, 'http://') or fn:startsWith(club.photo, 'https://')}">
		          <img src="${club.photo}" alt="${club.name} 로고"
		               onerror="this.remove();this.parentElement.innerHTML='<span>⚽</span>';">
		        </c:when>
		
		        <%-- /upload/a.png, /uploads/club/a.png --%>
		        <c:when test="${fn:startsWith(club.photo, '/')}">
		          <img src="${ctx}${club.photo}" alt="${club.name} 로고"
		               onerror="this.remove();this.parentElement.innerHTML='<span>⚽</span>';">
		        </c:when>
		
		        <%-- upload/a.png, uploads/club/a.png --%>
		        <c:when test="${fn:startsWith(club.photo, 'upload/') or fn:startsWith(club.photo, 'uploads/')}">
		          <img src="${ctx}/${club.photo}" alt="${club.name} 로고"
		               onerror="this.remove();this.parentElement.innerHTML='<span>⚽</span>';">
		        </c:when>
		
		        <%-- 파일명만 있는 경우: abc.png --%>
		        <c:otherwise>
		          <img src="${ctx}/upload/${club.photo}" alt="${club.name} 로고"
		               onerror="this.remove();this.parentElement.innerHTML='<span>⚽</span>';">
		        </c:otherwise>
		      </c:choose>
		
		    </c:when>
		    <c:otherwise>
		      <span>⚽</span>
		    </c:otherwise>
		  </c:choose>
		</div>
      <c:choose>
        <c:when test="${club.status eq 1}">
          <div class="td-status open"><span></span>모집중</div>
        </c:when>
        <c:when test="${club.status eq 2}">
          <div class="td-status closed"><span></span>모집마감</div>
        </c:when>
        <c:otherwise>
          <div class="td-status closed"><span></span>비활성</div>
        </c:otherwise>
      </c:choose>
    </div>

    <div class="td-hero-main">
      <div class="td-eyebrow">CLUB PROFILE</div>
      <h1 class="td-title"><c:out value="${club.name}" /></h1>
      <div class="td-meta">
        <span>📍 <c:out value="${club.region}" /></span>
        <span>👑 <c:out value="${empty club.leaderNickname ? '클럽장' : club.leaderNickname}" /></span>
        <span>👥 <c:out value="${club.memberCount}" /> / <c:out value="${club.maxNumber}" />명</span>
        <span>📅 <fmt:formatDate value="${club.createdAt}" pattern="yyyy.MM.dd" /></span>
      </div>
      <p class="td-desc">
        <c:choose>
          <c:when test="${not empty club.descri}">
            <c:out value="${club.descri}" />
          </c:when>
          <c:otherwise>
            등록된 클럽 소개가 없습니다.
          </c:otherwise>
        </c:choose>
      </p>
    </div>

    <div class="td-hero-actions">
	  <div class="td-actions">
	    <c:choose>
	      <%-- 내가 클럽장 --%>
	      <c:when test="${isLeader}">
	        <a class="td-action primary"
	           href="${ctx}/user/team/manage.do?club_num=${club.clubNum}">
	          클럽 관리
	        </a>
	
	        <a class="td-action ghost"
	           href="${ctx}/user/dashboard.do">
	          내 대시보드
	        </a>
	      </c:when>
	
	      <%-- 내 소속팀 --%>
	      <c:when test="${isMyClub}">
	        <a class="td-action primary"
	           href="${ctx}/user/team/detail.do?club_num=${club.clubNum}">
	          내 팀 보기
	        </a>
	
	        <a class="td-action ghost"
	           href="${ctx}/com/team/list.do">
	          다른 클럽 보기
	        </a>
	      </c:when>
	
	      <%-- 비로그인 --%>
	      <c:when test="${empty sessionScope.loginUser}">
	        <button type="button"
	                class="td-action primary"
	                onclick="alert('로그인 후 가입 신청할 수 있습니다.'); location.href='${ctx}/users/loginUserForm.do';">
	          로그인 후 가입 가능
	        </button>
	
	        <a class="td-action ghost"
	           href="${ctx}/com/team/list.do">
	          목록으로
	        </a>
	      </c:when>
	
	      <%-- 이미 다른 팀 소속 --%>
	      <c:when test="${not empty myClub and myClub.clubNum ne club.clubNum}">
	        <button type="button"
	                class="td-action disabled"
	                disabled>
	          이미 소속팀이 있습니다
	        </button>
	
	        <a class="td-action ghost"
	           href="${ctx}/com/team/list.do">
	          목록으로
	        </a>
	      </c:when>
	      
	      <%-- 정원마감 --%>
			<c:when test="${club.maxNumber gt 0 and club.memberCount ge club.maxNumber}">
			  <button type="button"
			          class="td-action disabled"
			          disabled>
			    정원마감
			  </button>
			
			  <a class="td-action ghost"
			     href="${ctx}/com/team/list.do">
			    목록으로
			  </a>
			</c:when>
	
	      <%-- 모집마감 --%>
	      <c:when test="${club.status ne 1}">
	        <button type="button"
	                class="td-action disabled"
	                disabled>
	          모집마감
	        </button>
	
	        <a class="td-action ghost"
	           href="${ctx}/com/team/list.do">
	          목록으로
	        </a>
	      </c:when>
	
	      <%-- 이미 신청중 --%>
	      <c:when test="${joinRequestStatus eq 1}">
	        <button type="button"
	                class="td-action disabled"
	                disabled>
	          신청 대기중
	        </button>
	
	        <a class="td-action ghost"
	           href="${ctx}/com/team/list.do">
	          목록으로
	        </a>
	      </c:when>
	
	      <%-- 신청 가능 --%>
	      <c:otherwise>
	        <button type="button"
	                class="td-action primary"
	                onclick="openJoinRequestModal()">
	          가입 신청
	        </button>
	
	        <a class="td-action ghost"
	           href="${ctx}/com/team/list.do">
	          목록으로
	        </a>
	      </c:otherwise>
	    </c:choose>
	  </div>
	</div>
  </section>

  <%-- 본문 --%>
  <div class="td-layout">

    <main class="td-main">

      <%-- 핵심 지표 --%>
      <section class="td-panel">
        <div class="td-panel-head">
          <h2>CLUB SUMMARY</h2>
          <span>클럽 기본 정보</span>
        </div>

        <div class="td-summary-grid">
          <div class="td-summary-card">
            <div class="td-sval"><c:out value="${club.memberCount}" /></div>
            <div class="td-slabel">멤버수</div>
          </div>
          <div class="td-summary-card">
            <div class="td-sval"><c:out value="${club.maxNumber}" /></div>
            <div class="td-slabel">최대 인원</div>
          </div>
          <div class="td-summary-card">
            <div class="td-sval"><c:out value="${club.tierScore}" /></div>
            <div class="td-slabel">티어 점수</div>
          </div>
          <div class="td-summary-card">
            <div class="td-sval"><c:out value="${club.win + club.draw + club.loss}" /></div>
            <div class="td-slabel">경기수</div>
          </div>
        </div>
      </section>

      <%-- 전적 --%>
      <section class="td-panel">
        <div class="td-panel-head">
          <h2>CLUB RECORD</h2>
          <span>완료 경기 기준</span>
        </div>

        <div class="td-record-row">
          <div class="td-record-item win">
            <div class="num"><c:out value="${club.win}" /></div>
            <div class="lbl">승</div>
          </div>
          <div class="td-record-item draw">
            <div class="num"><c:out value="${club.draw}" /></div>
            <div class="lbl">무승부</div>
          </div>
          <div class="td-record-item loss">
            <div class="num"><c:out value="${club.loss}" /></div>
            <div class="lbl">패</div>
          </div>
        </div>
      </section>

      <%-- 클럽 소개 --%>
      <section class="td-panel">
        <div class="td-panel-head">
          <h2>ABOUT CLUB</h2>
          <span>소개</span>
        </div>

        <div class="td-content">
          <c:choose>
            <c:when test="${not empty club.descri}">
              <c:out value="${club.descri}" />
            </c:when>
            <c:otherwise>
              아직 작성된 소개가 없습니다.
            </c:otherwise>
          </c:choose>
        </div>
      </section>

      <%-- 멤버 --%>
      <section class="td-panel">
        <div class="td-panel-head">
          <h2>MEMBERS</h2>
          <span>활동 멤버</span>
        </div>

        <c:choose>
          <c:when test="${empty club.memberList}">
            <div class="td-empty">등록된 멤버 정보가 없습니다.</div>
          </c:when>
          <c:otherwise>
            <div class="td-members">
              <c:forEach var="m" items="${club.memberList}">
                <div class="td-member">
                  <div class="td-member-avatar ${m.role eq 2 ? 'leader' : ''}">
					  <c:choose>
					    <c:when test="${not empty m.profileImage}">
					
					      <c:choose>
					        <%-- 외부 URL --%>
					        <c:when test="${fn:startsWith(m.profileImage, 'http://') or fn:startsWith(m.profileImage, 'https://')}">
					          <img src="${m.profileImage}" alt="${m.nickname}"
					               onerror="this.remove();this.parentElement.innerHTML='<span>${fn:substring(m.nickname, 0, 1)}</span>';">
					        </c:when>
					
					        <%-- /upload/a.png, /uploads/profile/a.png --%>
					        <c:when test="${fn:startsWith(m.profileImage, '/')}">
					          <img src="${ctx}${m.profileImage}" alt="${m.nickname}"
					               onerror="this.remove();this.parentElement.innerHTML='<span>${fn:substring(m.nickname, 0, 1)}</span>';">
					        </c:when>
					
					        <%-- upload/a.png, uploads/profile/a.png --%>
					        <c:when test="${fn:startsWith(m.profileImage, 'upload/') or fn:startsWith(m.profileImage, 'uploads/')}">
					          <img src="${ctx}/${m.profileImage}" alt="${m.nickname}"
					               onerror="this.remove();this.parentElement.innerHTML='<span>${fn:substring(m.nickname, 0, 1)}</span>';">
					        </c:when>
					
					        <%-- 파일명만 있는 경우: abc.png --%>
					        <c:otherwise>
					          <img src="${ctx}/upload/${m.profileImage}" alt="${m.nickname}"
					               onerror="this.remove();this.parentElement.innerHTML='<span>${fn:substring(m.nickname, 0, 1)}</span>';">
					        </c:otherwise>
					      </c:choose>
					
					    </c:when>
					    <c:otherwise>
					      <span><c:out value="${fn:substring(m.nickname, 0, 1)}" /></span>
					    </c:otherwise>
					  </c:choose>
					</div>
                  <div class="td-member-info">
                    <div class="name"><c:out value="${m.nickname}" /></div>
                    <div class="role"><c:out value="${m.role eq 2 ? '클럽장' : '팀원'}" /></div>
                  </div>
                </div>
              </c:forEach>
            </div>
          </c:otherwise>
        </c:choose>
      </section>

    </main>

    <aside class="td-side">

      <section class="td-side-card">
        <div class="td-side-title">JOIN GUIDE</div>
        <p>
          가입 신청은 무소속 로그인 사용자만 가능합니다. 이미 소속 클럽이 있는 경우 새 클럽에 가입 신청할 수 없습니다.
        </p>
      </section>

      <section class="td-side-card">
        <div class="td-side-title">CLUB INFO</div>
        <div class="td-info-list">
          <div><span>상태</span><b><c:out value="${club.status eq 1 ? '모집중' : '모집마감'}" /></b></div>
          <div><span>지역</span><b><c:out value="${club.region}" /></b></div>
          <div><span>정원</span><b><c:out value="${club.maxNumber}" />명</b></div>
          <div><span>개설일</span><b><fmt:formatDate value="${club.createdAt}" pattern="yyyy.MM.dd" /></b></div>
        </div>
      </section>

      <section class="td-side-card action-card">
        <div class="td-side-title">QUICK ACTION</div>
        <a href="${ctx}/com/match/list.do">매치 찾기</a>
        <a href="${ctx}/com/team/list.do">클럽 목록</a>
        <c:if test="${empty myClub and loggedIn}">
          <a href="${ctx}/user/team/createForm.do">클럽 만들기</a>
        </c:if>
      </section>

    </aside>

  </div>
</div>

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

    <form method="post" action="${ctx}/user/team/apply.do">
      <input type="hidden" name="club_num" value="${club.clubNum}">
      <input type="hidden" name="returnUrl" value="${ctx}/com/team/detail.do?club_num=${club.clubNum}">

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
function openJoinRequestModal() {
  document.getElementById('joinRequestModal').style.display = 'block';
}

function closeJoinRequestModal() {
  document.getElementById('joinRequestModal').style.display = 'none';
}
</script>
<%@ include file="/WEB-INF/views/common/footer.jsp" %>
