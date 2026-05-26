<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>

<%--
  ════════════════════════════════════════════════════════════════
   USR-MAIN-DASHBOARD · dashboard.jsp
   사용자 대시보드
  ════════════════════════════════════════════════════════════════
--%>
 
<c:set var="pageTitle"  value="내 대시보드" />
<c:set var="useSidebar" value="user" />
<c:set var="activeSide" value="dashboard" />
<c:set var="pageCss"    value="dashboard.css?v=5" />
<c:set var="hideFooter" value="true" />
<c:set var="ctx" value="${pageContext.request.contextPath}" />

<%@ include file="/WEB-INF/views/common/header_dashboard.jsp" %>

<script>
  document.body.classList.add('page-user-dashboard');
</script>

<c:set var="defaultProfileImg" value="${ctx}/images/default-profile.svg" />
<c:set var="defaultClubImg" value="${ctx}/images/default-club.svg" />

<div class="user-dashboard-page">

  <%-- ═══════════════════════════════════════════════
       WELCOME BANNER
  ═══════════════════════════════════════════════ --%>
  <section class="welcome-banner">
    <div class="wb-left wb-user-profile">
      <div class="wb-profile-row">

        <a class="wb-avatar-link"
           href="${ctx}/user/mypage.do"
           title="마이페이지로 이동"
           aria-label="마이페이지로 이동">

          <c:set var="dashboardProfileSrc" value="${defaultProfileImg}" />

          <c:if test="${not empty dashboard.profileImage}">
            <c:choose>
              <%-- 외부 URL --%>
              <c:when test="${fn:startsWith(dashboard.profileImage, 'http://') or fn:startsWith(dashboard.profileImage, 'https://')}">
                <c:set var="dashboardProfileSrc" value="${dashboard.profileImage}" />
              </c:when>

              <%-- /upload/a.png, /uploads/profile/a.png --%>
              <c:when test="${fn:startsWith(dashboard.profileImage, '/')}">
                <c:set var="dashboardProfileSrc" value="${ctx}${dashboard.profileImage}" />
              </c:when>

              <%-- upload/a.png, uploads/profile/a.png --%>
              <c:when test="${fn:startsWith(dashboard.profileImage, 'upload/') or fn:startsWith(dashboard.profileImage, 'uploads/')}">
                <c:set var="dashboardProfileSrc" value="${ctx}/${dashboard.profileImage}" />
              </c:when>

              <%-- 파일명만 있는 경우 --%>
              <c:otherwise>
                <c:set var="dashboardProfileSrc" value="${ctx}/upload/${dashboard.profileImage}" />
              </c:otherwise>
            </c:choose>
          </c:if>

          <img class="wb-avatar-img"
               src="${dashboardProfileSrc}"
               alt="프로필 이미지"
               onerror="this.onerror=null; this.src='${defaultProfileImg}';">
        </a>

        <div class="wb-user-copy">
          <div class="wb-greet">환영합니다</div>

          <div class="wb-name">
            <span class="hl"><c:out value="${dashboard.nickname}" /></span> 님
          </div>

          <div class="wb-tags">
			<c:if test="${not empty dashboard.tierLabel}">
			  <div class="wb-tag wb-tier tier-${fn:toLowerCase(dashboard.tierLabel)}">
			    <c:out value="${dashboard.tierLabel}" />
			  </div>
			  <div class="wb-sep">/</div>
			</c:if>

            <c:if test="${not empty dashboard.primaryPosition}">
              <div class="wb-tag">
                <span class="icon">🦺</span>
                주포지션 : <c:out value="${dashboard.primaryPosition}" />
              </div>
            </c:if>

            <c:if test="${not empty dashboard.myClub}">
              <div class="wb-sep">/</div>
              <div class="wb-tag">
                <span class="icon">⚽</span>
                <c:out value="${dashboard.myClub.clubName}" />
              </div>
            </c:if>
          </div>
        </div>

      </div>
    </div>

    <c:choose>
      <c:when test="${not empty dashboard.myClub}">
        <div class="wb-right">
          <a class="wb-team-main"
             href="${ctx}/user/team/detail.do?club_num=${dashboard.myClub.clubNum}">

            <div class="wb-team-logo">
              <c:set var="dashboardClubPhotoSrc" value="${defaultClubImg}" />

              <c:if test="${not empty dashboard.myClub.clubPhoto}">
                <c:choose>
                  <%-- 외부 URL --%>
                  <c:when test="${fn:startsWith(dashboard.myClub.clubPhoto, 'http://') or fn:startsWith(dashboard.myClub.clubPhoto, 'https://')}">
                    <c:set var="dashboardClubPhotoSrc" value="${dashboard.myClub.clubPhoto}" />
                  </c:when>

                  <%-- /upload/a.png, /uploads/club/a.png --%>
                  <c:when test="${fn:startsWith(dashboard.myClub.clubPhoto, '/')}">
                    <c:set var="dashboardClubPhotoSrc" value="${ctx}${dashboard.myClub.clubPhoto}" />
                  </c:when>

                  <%-- upload/a.png, uploads/club/a.png --%>
                  <c:when test="${fn:startsWith(dashboard.myClub.clubPhoto, 'upload/') or fn:startsWith(dashboard.myClub.clubPhoto, 'uploads/')}">
                    <c:set var="dashboardClubPhotoSrc" value="${ctx}/${dashboard.myClub.clubPhoto}" />
                  </c:when>

                  <%-- 파일명만 있는 경우 --%>
                  <c:otherwise>
                    <c:set var="dashboardClubPhotoSrc" value="${ctx}/upload/${dashboard.myClub.clubPhoto}" />
                  </c:otherwise>
                </c:choose>
              </c:if>

              <img class="wb-team-logo-img"
                   src="${dashboardClubPhotoSrc}"
                   alt="${fn:escapeXml(dashboard.myClub.clubName)} 로고"
                   onerror="this.onerror=null; this.src='${defaultClubImg}';">
            </div>

            <div class="wb-team-name">
              <c:out value="${dashboard.myClub.clubName}" />
            </div>
          </a>

          <a class="wb-team-link"
             href="${ctx}/user/team/detail.do?club_num=${dashboard.myClub.clubNum}">
            클럽 정보 보기
          </a>
        </div>
      </c:when>

      <c:otherwise>
        <div class="wb-right empty">
          <div class="wb-team-logo">
            <img class="wb-team-logo-img"
                 src="${defaultClubImg}"
                 alt="기본 클럽 이미지">
          </div>
          <div class="wb-team-name">소속 팀 없음</div>
          <div class="wb-team-sub">클럽 가입하기</div>
        </div>
      </c:otherwise>
    </c:choose>
  </section>


  <%-- ═══════════════════════════════════════════════
       DASH GRID
  ═══════════════════════════════════════════════ --%>
  <section class="dash-grid">

    <%-- 1. 나의 기록 --%>
    <div class="panel">
      <div class="panel-header">
        <div class="panel-title">나의 기록</div>
        <a class="panel-more" href="${ctx}/user/mypage/stats.do">상세 스탯 →</a>
      </div>

      <div class="panel-body">
        <div class="stat-cards">
          <div class="stat-card">
            <div class="stat-icon">⚽</div>
            <div class="stat-content">
              <div class="stat-label">경기 수 / 승률</div>
              <div class="stat-val">
                <c:out value="${dashboard.playedCount}" />
                <span class="sep">/</span>
                <span class="hi"><c:out value="${dashboard.winRate}" />%</span>
              </div>
            </div>
            <div class="stat-arrow">›</div>
          </div>

          <div class="stat-card">
            <div class="stat-icon">🥅</div>
            <div class="stat-content">
              <div class="stat-label">골 / 어시스트</div>
              <div class="stat-val">
                <c:out value="${dashboard.goalCount}" />
                <span class="sep">/</span>
                <span class="hi"><c:out value="${dashboard.assistCount}" /></span>
              </div>
            </div>
            <div class="stat-arrow">›</div>
          </div>
        </div>

        <div class="mini-stats">
          <div class="mstat">
            <div class="mstat-val lime"><c:out value="${dashboard.winCount}" /></div>
            <div class="mstat-lbl">승</div>
          </div>

          <div class="mstat">
            <div class="mstat-val"><c:out value="${dashboard.drawCount}" /></div>
            <div class="mstat-lbl">무</div>
          </div>

          <div class="mstat">
            <div class="mstat-val red"><c:out value="${dashboard.loseCount}" /></div>
            <div class="mstat-lbl">패</div>
          </div>

          <div class="mstat">
            <div class="mstat-val"><c:out value="${dashboard.momCount}" /></div>
            <div class="mstat-lbl">MOM</div>
          </div>
        </div>
      </div>
    </div>


    <%-- 2. 경기 일정 및 결과 --%>
    <div class="panel">
      <div class="panel-header">
        <div class="panel-title">경기 일정 및 결과</div>
        <a class="panel-more" href="${ctx}/match/myMatchList.do">전체 보기 →</a>
      </div>

      <div class="panel-body">
        <c:choose>
          <c:when test="${empty dashboard.matches}">
            <div class="bs-empty">
              <div class="bs-empty-icon">⚽</div>
              <div class="bs-empty-msg">예정된 매치가 없습니다</div>
            </div>
          </c:when>

          <c:otherwise>
            <div class="match-list">
              <c:forEach var="m" items="${dashboard.matches}">
                <a class="match-item" href="${ctx}/com/match/detail.do?matchNum=${m.matchNum}">
                  <div class="mi-date">
                    <div class="md">
                      <fmt:formatDate value="${m.matchDate}" pattern="MM.dd" />
                    </div>
                    <div class="mwd">
                      <c:out value="${m.weekday}" />
                    </div>
                  </div>

                  <div class="mi-info">
                    <div class="mi-time">
                      <c:out value="${m.timeLabel}" />
                    </div>
                    <div class="mi-teams">
                      <c:out value="${m.teamsLine}" />
                    </div>
                    <div class="mi-venue">
                      <c:out value="${m.venue}" />
                    </div>
                  </div>

                  <div class="mi-status">
                    <c:choose>
                      <c:when test="${m.status eq 'UPCOMING'}">
                        <div class="status-chip sc-upcoming">경기 예정</div>
                      </c:when>

                      <c:when test="${m.status eq 'WIN'}">
                        <div class="status-chip sc-win">
                          <div class="sc-result"><c:out value="${m.scoreLabel}" /></div>
                          <div class="sc-label">경기 결과</div>
                        </div>
                      </c:when>

                      <c:when test="${m.status eq 'DRAW'}">
                        <div class="status-chip sc-draw">
                          <div class="sc-result"><c:out value="${m.scoreLabel}" /></div>
                          <div class="sc-label">경기 결과</div>
                        </div>
                      </c:when>

                      <c:when test="${m.status eq 'LOSS'}">
                        <div class="status-chip sc-loss">
                          <div class="sc-result"><c:out value="${m.scoreLabel}" /></div>
                          <div class="sc-label">경기 결과</div>
                        </div>
                      </c:when>

                      <c:otherwise>
                        <div class="status-chip sc-done">종료</div>
                      </c:otherwise>
                    </c:choose>
                  </div>
                </a>
              </c:forEach>
            </div>
          </c:otherwise>
        </c:choose>
      </div>
    </div>


    <%-- 3. 내가 쓴 게시글 --%>
    <div class="panel">
      <div class="panel-header">
        <div class="panel-title">내가 쓴 게시글</div>
        <a class="panel-more" href="${ctx}/com/community/myPosts.do">더보기 →</a>
      </div>

      <div class="panel-body">
        <c:choose>
          <c:when test="${empty dashboard.myPosts}">
            <div class="bs-empty">
              <div class="bs-empty-icon">📝</div>
              <div class="bs-empty-msg">작성한 게시글이 없습니다</div>
            </div>
          </c:when>

          <c:otherwise>
            <div class="post-list">
              <c:forEach var="p" items="${dashboard.myPosts}">
				<c:set var="postHref" value="${ctx}/com/community/detail.do?board_num=${p.boardNum}" />
				
				<c:if test="${p.category eq 'TEAM'}">
				  <c:set var="postHref" value="${ctx}/user/team/board/detail.do?board_num=${p.boardNum}" />
				</c:if>
				
				<a class="post-item" href="${postHref}">
                  <span class="pi-badge pib-${fn:toLowerCase(p.category)}">
                    <c:out value="${p.categoryLabel}" />
                  </span>
                  <span class="pi-title">
                    <c:out value="${p.title}" />
                  </span>
                  <span class="pi-date">
                    <fmt:formatDate value="${p.createdAt}" pattern="MM.dd" />
                  </span>
                </a>
              </c:forEach>
            </div>
          </c:otherwise>
        </c:choose>
      </div>
    </div>


    <%-- 4. 최근 채팅 --%>
    <div class="panel">
      <div class="panel-header">
        <div class="panel-title">최근 채팅</div>
        <a class="panel-more" href="${ctx}/user/chat/list.do">더보기 →</a>
      </div>

      <div class="panel-body">
        <c:choose>
          <c:when test="${empty dashboard.chats}">
            <div class="bs-empty">
              <div class="bs-empty-icon">💬</div>
              <div class="bs-empty-msg">대화 중인 상대가 없습니다</div>
              <a class="bs-empty-link" href="${ctx}/user/chat/list.do">
                채팅 목록 보기
              </a>
            </div>
          </c:when>

          <c:otherwise>
            <div class="chat-list dash-chat-list">
              <c:forEach var="c" items="${dashboard.chats}">
                <a class="chat-item ${c.unreadCount > 0 ? 'unread' : ''}"
                   href="${ctx}/user/chat/room.do?chatroomNum=${c.chatroomNum}">

                  <div class="ci-avatar-wrap">
                    <c:set var="chatPartnerProfileSrc" value="${defaultProfileImg}" />

                    <c:if test="${not empty c.partnerProfileImage}">
                      <c:choose>
                        <%-- 외부 URL --%>
                        <c:when test="${fn:startsWith(c.partnerProfileImage, 'http://') or fn:startsWith(c.partnerProfileImage, 'https://')}">
                          <c:set var="chatPartnerProfileSrc" value="${c.partnerProfileImage}" />
                        </c:when>

                        <%-- /upload/a.png, /uploads/profile/a.png --%>
                        <c:when test="${fn:startsWith(c.partnerProfileImage, '/')}">
                          <c:set var="chatPartnerProfileSrc" value="${ctx}${c.partnerProfileImage}" />
                        </c:when>

                        <%-- upload/a.png, uploads/profile/a.png --%>
                        <c:when test="${fn:startsWith(c.partnerProfileImage, 'upload/') or fn:startsWith(c.partnerProfileImage, 'uploads/')}">
                          <c:set var="chatPartnerProfileSrc" value="${ctx}/${c.partnerProfileImage}" />
                        </c:when>

                        <%-- 파일명만 있는 경우 --%>
                        <c:otherwise>
                          <c:set var="chatPartnerProfileSrc" value="${ctx}/upload/${c.partnerProfileImage}" />
                        </c:otherwise>
                      </c:choose>
                    </c:if>

                    <img class="ci-avatar"
                         src="${chatPartnerProfileSrc}"
                         alt="${fn:escapeXml(c.partnerName)} 프로필"
                         onerror="this.onerror=null; this.src='${defaultProfileImg}';">

                    <c:if test="${c.unreadCount > 0}">
                      <span class="ci-avatar-dot"></span>
                    </c:if>
                  </div>

                  <div class="ci-body">
                    <div class="ci-topline">
                      <div class="ci-sender">
                        <c:out value="${c.partnerName}" />
                      </div>

                      <c:if test="${c.mineLastMessage}">
                        <span class="ci-mine-badge">ME</span>
                      </c:if>
                    </div>

                    <div class="ci-preview">
                      <c:out value="${c.preview}" />
                    </div>

                    <c:if test="${not empty c.boardTitle}">
                      <div class="ci-context">
                        <c:out value="${c.boardTitle}" />
                      </div>
                    </c:if>
                  </div>

                  <div class="ci-right">
                    <div class="ci-time">
                      <c:out value="${c.timeLabel}" />
                    </div>

                    <c:if test="${c.unreadCount > 0}">
                      <div class="ci-unread">
                        <c:out value="${c.unreadCount}" />
                      </div>
                    </c:if>
                  </div>
                </a>
              </c:forEach>
            </div>
          </c:otherwise>
        </c:choose>
      </div>
    </div>

  </section>


  <%-- ═══════════════════════════════════════════════
       BOTTOM ROW
  ═══════════════════════════════════════════════ --%>
 <section class="bottom-row">

  <%-- 포인트 잔액 --%>
  <div class="mini-panel">
    <div class="mp-title">포인트 잔액</div>
	<br>
    <div class="point-bal">
      <span class="pb-label">현재 보유 포인트</span>

      <div style="display:flex;align-items:baseline;gap:4px">
        <span class="pb-val">
          <fmt:formatNumber value="${dashboard.pointBalance}" pattern="#,###" />
        </span>
        <span class="pb-unit">P</span>
      </div>
    </div>

    <div class="pb-row">
      <a class="btn-charge" href="${ctx}/usr/shop/charge.do">+ 충전하기</a>
      <a class="btn-charge muted" href="${ctx}/usr/shop/list.do">아이템 샵</a>
    </div>
  </div>


  <%-- 최근 알림 --%>
  <div class="mini-panel">
    <div style="display:flex;align-items:center;justify-content:space-between;gap:12px;">
      <div class="mp-title">최근 알림</div>
      <a class="panel-more" href="${ctx}/user/notification/list.do">전체 알림 보기 →</a>
    </div>

    <c:choose>
      <c:when test="${empty dashboard.recentAlarms}">
        <div class="bs-empty">
          <div class="bs-empty-icon">🔔</div>
          <div class="bs-empty-msg">새로운 알림이 없습니다</div>
        </div>
      </c:when>

      <c:otherwise>
        <div class="alarm-list">
          <c:forEach var="a" items="${dashboard.recentAlarms}" end="3">
            <div class="alarm-item">
              <div class="alarm-dot ${a.unread ? 'new' : 'old'}"></div>

              <div class="alarm-content">
                <div class="alarm-text">
                  <c:if test="${not empty a.emText}">
                    <span class="em">
                      <c:out value="${a.emText}" />
                    </span>
                  </c:if>

                  <c:out value=" ${a.bodyText}" />
                </div>

                <div class="alarm-time">
                  <c:out value="${a.timeLabel}" />
                </div>
              </div>
            </div>
          </c:forEach>
        </div>
      </c:otherwise>
    </c:choose>
  </div>

</section>

</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>