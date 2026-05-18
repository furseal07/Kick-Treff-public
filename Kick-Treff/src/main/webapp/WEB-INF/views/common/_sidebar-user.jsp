<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%--
═══════════════════════════════════════════════════════════════════
  사용자 대시보드 사이드바
  - 사용자(USR) + 클럽장(LDR) 공통
  - 클럽장이면 '클럽 운영' 메뉴 추가 노출
═══════════════════════════════════════════════════════════════════ --%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />

<%-- 
  sessionScope.loginUser는 UsersVO.
  현재 UsersVO에는 roleLabel, myClubNum getter가 없으므로
  숫자 role 값과 별도 session 속성으로 처리한다.

  USERS.role 기준:
  1 = 일반 사용자
  3 = 심판
  9 = 관리자
--%>
<c:set var="userRole" value="USR" />

<c:if test="${not empty sessionScope.loginUser}">
  <c:choose>
    <c:when test="${sessionScope.loginUser.role == 9}">
      <c:set var="userRole" value="ADM" />
    </c:when>
    <c:when test="${sessionScope.loginUser.role == 3}">
      <c:set var="userRole" value="REF" />
    </c:when>
    <c:otherwise>
      <c:set var="userRole" value="USR" />
    </c:otherwise>
  </c:choose>
</c:if>

<%--
  클럽장 여부는 USERS.role이 아니라 clubs_member.role 기준.
  sessionScope.clubRole = 2 또는 sessionScope.isClubLeader = true이면 LDR.
--%>
<c:if test="${sessionScope.clubRole == 2 or sessionScope.isClubLeader eq true}">
  <c:set var="userRole" value="LDR" />
</c:if>

<%--
  클럽 게시판 링크용 클럽 번호.
  기본은 sessionScope.myClubNum을 사용한다.
  단, 클럽 상세 페이지처럼 request에 club 객체가 있는 화면에서는 club.clubNum을 fallback으로 사용한다.
--%>
<c:set var="sidebarClubNum" value="${sessionScope.myClubNum}" />

<c:if test="${(empty sidebarClubNum or sidebarClubNum <= 0) and not empty club}">
  <c:set var="sidebarClubNum" value="${club.clubNum}" />
</c:if>

<c:set var="hasClub" value="${not empty sidebarClubNum and sidebarClubNum > 0}" />

<aside class="kt-sidebar">
  <%-- 마이페이지 --%>
  <div class="sb-section">
    <div class="sb-group-title">마이페이지</div>

    <a class="sb-item ${activeSide eq 'mypage' ? 'on' : ''}"
       href="${ctx}/user/mypage.do">
      <span class="sb-dot"></span>내 정보
    </a>

    <a class="sb-item ${activeSide eq 'club-my-apps' ? 'on' : ''}"
       href="${ctx}/user/team/applications.do">
      <span class="sb-dot"></span>내 가입 신청 목록
    </a>

<%--     <a class="sb-item ${activeSide eq 'mypage-stats' ? 'on' : ''}"
       href="${ctx}/user/mypage/stats.do">
      <span class="sb-dot"></span>개인 스탯
    </a>--%>
  </div>
  <div class="sb-divider"></div>	
  
  <%-- 내 클럽 --%>
  <c:choose>
    <c:when test="${userRole eq 'LDR'}">
      <div class="sb-section">
        <div class="sb-group-title">내 클럽 운영</div>
        <a class="sb-item ${activeSide eq 'club-info'    ? 'on' : ''}" href="${ctx}/user/team/detail.do">
          <span class="sb-dot"></span>클럽 정보
        </a>
        <a class="sb-item ${activeSide eq 'club-edit'    ? 'on' : ''}" href="${ctx}/user/team/updateForm.do">
          <span class="sb-dot"></span>클럽 정보 수정
        </a>
        <a class="sb-item ${activeSide eq 'club-board' ? 'on' : ''}"
		   href="${ctx}/user/team/board/list.do?club_num=${sidebarClubNum}">
		  <span class="sb-dot"></span>클럽 게시판
		</a>
        <a class="sb-item ${activeSide eq 'club-apps-manage' ? 'on' : ''}"
		   href="${ctx}/user/team/applications/manage.do">
		  <span class="sb-dot"></span>가입 신청 관리
		
		  <c:if test="${not empty pendingJoinCount and pendingJoinCount > 0}">
		    <span class="sb-badge">${pendingJoinCount}</span>
		  </c:if>
		</a>
        <a class="sb-item ${activeSide eq 'club-members' ? 'on' : ''}"
		   href="${ctx}/user/team/members.do">
		  <span class="sb-dot"></span>클럽 선수 관리
		</a>
        <a class="sb-item ${activeSide eq 'club-disband' ? 'on' : ''}" href="${ctx}/user/team/disbandForm.do?club_num=${sidebarClubNum}">
          <span class="sb-dot"></span>클럽 해체
        </a>
      </div>
      <div class="sb-divider"></div>
    </c:when>
    <c:when test="${hasClub}">
      <div class="sb-section">
        <div class="sb-group-title">내 클럽</div>
        <a class="sb-item ${activeSide eq 'club-info' ? 'on' : ''}" href="${ctx}/user/team/detail.do">
  			<span class="sb-dot"></span>클럽 정보
		</a>
		<a class="sb-item ${activeSide eq 'club-board' ? 'on' : ''}"
		   href="${ctx}/user/team/board/list.do?club_num=${sidebarClubNum}">
		  <span class="sb-dot"></span>클럽 게시판
		</a>
        <a class="sb-item ${activeSide eq 'club-leave' ? 'on' : ''}" href="${ctx}/user/team/leave.do">
		  <span class="sb-dot"></span>클럽 탈퇴
		</a>
      </div>
      <div class="sb-divider"></div>
    </c:when>
    <c:otherwise>
      <div class="sb-section">
        <div class="sb-group-title">클럽 가입/생성</div>
        <a class="sb-item ${activeSide eq 'club-list'    ? 'on' : ''}" href="${ctx}/user/team/list.do">
          <span class="sb-dot"></span>클럽 찾기
        </a>
        <a class="sb-item ${activeSide eq 'club-create'  ? 'on' : ''}" href="${pageContext.request.contextPath}/user/team/createForm.do">
          <span class="sb-dot"></span>클럽 생성
        </a>
      </div>
      <div class="sb-divider"></div>
    </c:otherwise>
  </c:choose>

  <%-- 매치/경기 --%>
  <div class="sb-section">
    <div class="sb-group-title">매치 · 경기</div>
    <a class="sb-item ${activeSide eq 'match-list'   ? 'on' : ''}" href="${ctx}/match/clubMatchList.do">
      <span class="sb-dot"></span>경기 참여 선택
    </a>
    <a class="sb-item ${activeSide eq 'match-applications'   ? 'on' : ''}" href="${ctx}/match/received.do">
      <span class="sb-dot"></span>내 매치 신청 현황
    </a>
    <a class="sb-item ${activeSide eq 'my-match-applications'   ? 'on' : ''}" href="${ctx}/match/my_match.do">
      <span class="sb-dot"></span>클럽 매치신청 현황
    </a>
    <a class="sb-item ${activeSide eq 'my-matches'   ? 'on' : ''}" href="${ctx}/match/myMatchList.do">
      <span class="sb-dot"></span>내 경기 목록
    </a>
  </div>
  <div class="sb-divider"></div>

	  <%-- 선수/채팅 --%>
	<div class="sb-section">
	    <div class="sb-group-title">선수 · 채팅</div>
	
	    <a class="sb-item ${activeSide eq 'player-find' ? 'on' : ''}"
	        href="${ctx}/user/player/find.do">
	        <span class="sb-dot"></span>
	        선수 찾기
	    </a>
	
	    <a class="sb-item ${activeSide eq 'chat-list' ? 'on' : ''}"
	       href="${ctx}/user/chat/list.do">
	        <span class="sb-dot"></span>
	        채팅 목록
	
	        <c:if test="${not empty unreadChatCount and unreadChatCount > 0}">
	            <span class="sb-badge">
	                <c:out value="${unreadChatCount}" />
	            </span>
	        </c:if>
	    </a>
	</div>
	
	<div class="sb-divider"></div>
<%-- 
  포인트 샵
  <div class="sb-section">
    <div class="sb-group-title">포인트 샵</div>
    <a class="sb-item ${activeSide eq 'shop'         ? 'on' : ''}" href="${ctx}/shop">
      <span class="sb-dot"></span>상점
    </a>
    <a class="sb-item ${activeSide eq 'my-items'     ? 'on' : ''}" href="${ctx}/shop/my-items">
      <span class="sb-dot"></span>내 아이템
    </a>
    <a class="sb-item ${activeSide eq 'point-charge' ? 'on' : ''}" href="${ctx}/shop/charge">
      <span class="sb-dot"></span>충전소
    </a>
  </div>
  <div class="sb-divider"></div>
--%>
  <%-- 고객센터 --%>
  <div class="sb-section">
    <div class="sb-group-title">고객센터</div>
    <a class="sb-item ${activeSide eq 'cs-faq'     ? 'on' : ''}" href="${ctx}/cs/faq">
      <span class="sb-dot"></span>FAQ
    </a>
    <a class="sb-item ${activeSide eq 'cs-inquiry' ? 'on' : ''}" href="${ctx}/cs/inquiry">
      <span class="sb-dot"></span>문의하기
    </a>
    <a class="sb-item ${activeSide eq 'cs-my'      ? 'on' : ''}" href="${ctx}/cs/my">
      <span class="sb-dot"></span>내 문의내역
      <c:if test="${not empty answeredInquiryCount and answeredInquiryCount > 0}">
        <span class="sb-badge red">${answeredInquiryCount}</span>
      </c:if>
    </a>
  </div>
  <div class="sb-divider"></div>

  <%-- 알림 --%>
  <div class="sb-section">
    <div class="sb-group-title">알림</div>
    <a class="sb-item ${activeSide eq 'notifications' ? 'on' : ''}" href="${ctx}/user/notification/list.do">
      <span class="sb-dot"></span>내 알림
      <c:if test="${not empty unreadNotiCount and unreadNotiCount > 0}">
        <span class="sb-badge">${unreadNotiCount}</span>
      </c:if>
    </a>
  </div>

</aside>
