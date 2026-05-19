<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>

<%--
  사용자 대시보드 - 선수 상세 화면

  URL:
  /user/player/detail.do?userNum=상대회원번호

  Action에서 전달받는 값:
  - player
  - targetUserNum
  - loginUserNum
--%>

<c:set var="pageTitle" value="선수 프로필" />
<c:set var="useSidebar" value="user" />
<c:set var="activeSide" value="player-find" />
<c:set var="pageCss" value="player-detail.css" />
<c:set var="ctx" value="${pageContext.request.contextPath}" />

<%@ include file="/WEB-INF/views/common/header_dashboard.jsp" %>

<div class="player-detail-page">

    <!-- 상단 뒤로가기 -->
    <div class="pd-top-nav">
        <a class="pd-back-link" href="${ctx}/user/player/find.do">
            ‹ 선수 찾기로 돌아가기
        </a>
    </div>


    <!-- HERO -->
    <section class="pd-hero">

        <div class="pd-hero-main">

            <!-- 프로필 이미지 -->
            <div class="pd-avatar-wrap">
			    <c:choose>
			        <c:when test="${not empty player.profileImage}">
			
			            <c:choose>
			                <%-- 외부 URL --%>
			                <c:when test="${fn:startsWith(player.profileImage, 'http://') or fn:startsWith(player.profileImage, 'https://')}">
			                    <c:set var="detailProfileSrc" value="${player.profileImage}" />
			                </c:when>
			
			                <%-- /upload/a.png, /uploads/profile/a.png --%>
			                <c:when test="${fn:startsWith(player.profileImage, '/')}">
			                    <c:set var="detailProfileSrc" value="${ctx}${player.profileImage}" />
			                </c:when>
			
			                <%-- upload/a.png, uploads/profile/a.png --%>
			                <c:when test="${fn:startsWith(player.profileImage, 'upload/') or fn:startsWith(player.profileImage, 'uploads/')}">
			                    <c:set var="detailProfileSrc" value="${ctx}/${player.profileImage}" />
			                </c:when>
			
			                <%-- 파일명만 있는 경우 --%>
			                <c:otherwise>
			                    <c:set var="detailProfileSrc" value="${ctx}/upload/${player.profileImage}" />
			                </c:otherwise>
			            </c:choose>
			
			            <img class="pd-avatar-img"
			                 src="${detailProfileSrc}"
			                 alt="선수 프로필 이미지"
			                 onerror="this.parentElement.insertAdjacentHTML('afterbegin','<div class=&quot;pd-avatar-default&quot;>👤</div>');this.remove();">
			
			        </c:when>
			
			        <c:otherwise>
			            <div class="pd-avatar-default">
			                <c:out value="${player.initial}" />
			            </div>
			        </c:otherwise>
			    </c:choose>
			
			    <c:if test="${player.canChat}">
			        <span class="pd-avatar-dot"></span>
			    </c:if>
			</div>


            <!-- 기본 정보 -->
            <div class="pd-hero-info">

                <div class="pd-eyebrow">
                    PLAYER
                </div>

                <div class="pd-name-row">
                    <h1 class="pd-name">
                        <c:out value="${player.nickname}" />
                    </h1>

                    <c:choose>
                        <c:when test="${player.clubLeader}">
                            <span class="pd-role-badge leader">LDR</span>
                        </c:when>
                        <c:otherwise>
                            <span class="pd-role-badge user">USR</span>
                        </c:otherwise>
                    </c:choose>

                    <c:choose>
                        <c:when test="${player.status == 1}">
                            <span class="pd-status-badge active">ACTIVE</span>
                        </c:when>
                        <c:when test="${player.status == 2}">
                            <span class="pd-status-badge warn">SUSPENDED</span>
                        </c:when>
                        <c:otherwise>
                            <span class="pd-status-badge muted">DELETED</span>
                        </c:otherwise>
                    </c:choose>
                </div>

                <div class="pd-login-id">
                    @<c:out value="${player.loginId}" />
                </div>

                <p class="pd-headline">
                    <c:out value="${player.displayHeadline}" />
                </p>

                <div class="pd-tags">
                    <span class="pd-tier ${player.tierClassName}">
                        <c:out value="${player.displayTierLabel}" />
                    </span>

                    <span class="pd-tag">
                        <span class="pd-tag-label">POSITION</span>
                        <c:out value="${player.positionText}" />
                    </span>

                    <span class="pd-tag ${player.hasClub ? '' : 'free'}">
                        <span class="pd-tag-label">CLUB</span>
                        <c:out value="${player.displayClubName}" />
                    </span>
                </div>
            </div>
        </div>


        <!-- CTA -->
        <div class="pd-hero-actions">

            <c:choose>
                <c:when test="${player.canChat}">
                    <%--
                      다음 단계에서 /user/chat/start.do Action을 만들면 바로 동작한다.
                      이 버튼은 기존 채팅방 재사용 또는 새 채팅방 생성 후 채팅방으로 이동한다.
                    --%>
					<a class="pd-btn primary block"
					   href="${ctx}/user/chat/start.do?targetUserNum=${player.userNum}">
					    1:1 채팅 시작
					</a>
                </c:when>

                <c:otherwise>
                    <button class="pd-btn primary disabled"
                            type="button"
                            disabled>
                        채팅 불가
                    </button>
                </c:otherwise>
            </c:choose>

            <button class="pd-btn ghost"
                    type="button"
                    onclick="showReportComingSoon();">
                신고
            </button>

            <a class="pd-btn outline"
               href="${ctx}/user/player/find.do">
                목록
            </a>
        </div>
    </section>


    <!-- 핵심 스탯 -->
    <section class="pd-stat-grid">

        <div class="pd-stat-card">
            <div class="pd-stat-label">MATCHES</div>
            <div class="pd-stat-value">
                <c:out value="${player.matchCount}" />
            </div>
            <div class="pd-stat-desc">누적 경기</div>
        </div>

        <div class="pd-stat-card goal">
            <div class="pd-stat-label">GOALS</div>
            <div class="pd-stat-value">
                <c:out value="${player.goalCount}" />
            </div>
            <div class="pd-stat-desc">총 득점</div>
        </div>

        <div class="pd-stat-card assist">
            <div class="pd-stat-label">ASSISTS</div>
            <div class="pd-stat-value">
                <c:out value="${player.assistCount}" />
            </div>
            <div class="pd-stat-desc">총 어시스트</div>
        </div>

        <div class="pd-stat-card point">
            <div class="pd-stat-label">POINTS</div>
            <div class="pd-stat-value">
                <c:out value="${player.attackPoint}" />
            </div>
            <div class="pd-stat-desc">공격 포인트</div>
        </div>

    </section>


    <!-- 본문 -->
    <section class="pd-content-grid">

        <!-- 왼쪽: 프로필 / 클럽 -->
        <div class="pd-left-col">

            <!-- 프로필 요약 -->
            <div class="pd-panel">
                <div class="pd-panel-head">
                    <div>
                        <h2 class="pd-panel-title">프로필 요약</h2>
                        <p class="pd-panel-desc">선수의 기본 정보와 활동 상태입니다.</p>
                    </div>
                </div>

                <div class="pd-info-list">

                    <div class="pd-info-row">
                        <div class="pd-info-label">닉네임</div>
                        <div class="pd-info-value">
                            <c:out value="${player.nickname}" />
                        </div>
                    </div>

                    <div class="pd-info-row">
                        <div class="pd-info-label">아이디</div>
                        <div class="pd-info-value mono">
                            @<c:out value="${player.loginId}" />
                        </div>
                    </div>

                    <div class="pd-info-row">
                        <div class="pd-info-label">가입일</div>
                        <div class="pd-info-value">
                            <c:choose>
                                <c:when test="${not empty player.createdAtLabel}">
                                    <c:out value="${player.createdAtLabel}" />
                                </c:when>
                                <c:otherwise>-</c:otherwise>
                            </c:choose>
                        </div>
                    </div>

                    <div class="pd-info-row">
                        <div class="pd-info-label">최근 접속</div>
                        <div class="pd-info-value">
                            <c:out value="${player.displayLastLoginLabel}" />
                        </div>
                    </div>

                    <div class="pd-info-row">
                        <div class="pd-info-label">주 포지션</div>
                        <div class="pd-info-value">
                            <c:out value="${player.primaryPosition}" />
                        </div>
                    </div>

                    <div class="pd-info-row">
                        <div class="pd-info-label">부 포지션</div>
                        <div class="pd-info-value">
                            <c:choose>
                                <c:when test="${player.hasSubPositions}">
                                    <c:out value="${player.subPositions}" />
                                </c:when>
                                <c:otherwise>미설정</c:otherwise>
                            </c:choose>
                        </div>
                    </div>

                    <div class="pd-info-row">
                        <div class="pd-info-label">티어 점수</div>
                        <div class="pd-info-value strong">
                            <fmt:formatNumber value="${player.tierScore}" pattern="#,###" />
                            <span class="pd-unit">점</span>
                        </div>
                    </div>

                </div>
            </div>


            <!-- 소속 클럽 -->
            <div class="pd-panel">
                <div class="pd-panel-head">
                    <div>
                        <h2 class="pd-panel-title">소속 클럽</h2>
                        <p class="pd-panel-desc">현재 활동 중인 클럽 정보입니다.</p>
                    </div>
                </div>

                <c:choose>
                    <c:when test="${player.hasClub}">
                        <div class="pd-club-card">

                            <div class="pd-club-logo-wrap">
                                <c:choose>
                                    <c:when test="${not empty player.clubPhoto}">

									    <c:choose>
									        <%-- 외부 URL --%>
									        <c:when test="${fn:startsWith(player.clubPhoto, 'http://') or fn:startsWith(player.clubPhoto, 'https://')}">
									            <c:set var="detailClubPhotoSrc" value="${player.clubPhoto}" />
									        </c:when>
									
									        <%-- /upload/a.png, /uploads/club/a.png --%>
									        <c:when test="${fn:startsWith(player.clubPhoto, '/')}">
									            <c:set var="detailClubPhotoSrc" value="${ctx}${player.clubPhoto}" />
									        </c:when>
									
									        <%-- upload/a.png, uploads/club/a.png --%>
									        <c:when test="${fn:startsWith(player.clubPhoto, 'upload/') or fn:startsWith(player.clubPhoto, 'uploads/')}">
									            <c:set var="detailClubPhotoSrc" value="${ctx}/${player.clubPhoto}" />
									        </c:when>
									
									        <%-- 파일명만 있는 경우 --%>
									        <c:otherwise>
									            <c:set var="detailClubPhotoSrc" value="${ctx}/upload/${player.clubPhoto}" />
									        </c:otherwise>
									    </c:choose>
									
									    <img class="pd-club-logo"
									         src="${detailClubPhotoSrc}"
									         alt="클럽 로고"
									         onerror="this.parentElement.innerHTML='<div class=&quot;pd-club-logo pd-club-logo-default&quot;>FC</div>';">
									
									</c:when>

                                    <c:otherwise>
                                        <div class="pd-club-logo pd-club-logo-default">
                                            FC
                                        </div>
                                    </c:otherwise>
                                </c:choose>
                            </div>

                            <div class="pd-club-body">
                                <div class="pd-club-name">
                                    <c:out value="${player.clubName}" />

                                    <c:if test="${player.clubLeader}">
                                        <span class="pd-club-leader-badge">LEADER</span>
                                    </c:if>
                                </div>

                                <div class="pd-club-meta">
                                    입단일
                                    <c:choose>
                                        <c:when test="${not empty player.clubJoinedLabel}">
                                            <c:out value="${player.clubJoinedLabel}" />
                                        </c:when>
                                        <c:otherwise>-</c:otherwise>
                                    </c:choose>
                                </div>

                                <a class="pd-club-link"
                                   href="${ctx}/user/team/detail.do?club_num=${player.clubNum}">
                                    클럽 정보 보기 →
                                </a>
                            </div>
                        </div>
                    </c:when>

                    <c:otherwise>
                        <div class="pd-empty-box">
                            <div class="pd-empty-icon">⚽</div>
                            <div class="pd-empty-title">무소속 선수입니다</div>
                            <div class="pd-empty-desc">
                                현재 소속된 클럽이 없습니다. 팀 가입 또는 매칭 제안 가능성이 높은 선수입니다.
                            </div>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>


        <!-- 오른쪽: 기록 / 활동 -->
        <div class="pd-right-col">

            <!-- 경기 기록 -->
            <div class="pd-panel">
                <div class="pd-panel-head">
                    <div>
                        <h2 class="pd-panel-title">경기 기록</h2>
                        <p class="pd-panel-desc">누적 경기 데이터를 기반으로 표시합니다.</p>
                    </div>
                </div>

                <div class="pd-record-grid">

                    <div class="pd-record-card">
                        <div class="pd-record-label">경기당 골</div>
                        <div class="pd-record-value">
                            <fmt:formatNumber value="${player.avgGoal}" pattern="0.0" />
                        </div>
                    </div>

                    <div class="pd-record-card">
                        <div class="pd-record-label">경기당 어시</div>
                        <div class="pd-record-value">
                            <fmt:formatNumber value="${player.avgAssist}" pattern="0.0" />
                        </div>
                    </div>

                    <div class="pd-record-card">
                        <div class="pd-record-label">경기당 공격P</div>
                        <div class="pd-record-value">
                            <fmt:formatNumber value="${player.avgAttackPoint}" pattern="0.0" />
                        </div>
                    </div>

                    <div class="pd-record-card">
                        <div class="pd-record-label">MOM</div>
                        <div class="pd-record-value amber">
                            <c:out value="${player.momCount}" />
                        </div>
                    </div>

                </div>

                <div class="pd-summary-box">
                    <div class="pd-summary-title">활동 요약</div>
                    <p class="pd-summary-text">
                        <c:out value="${player.displayActivityNote}" />
                    </p>
                </div>
            </div>


            <!-- 매너 / 티어 -->
            <div class="pd-panel">
                <div class="pd-panel-head">
                    <div>
                        <h2 class="pd-panel-title">티어 · 매너</h2>
                        <p class="pd-panel-desc">티어 점수와 매너 투표 누적 정보를 확인합니다.</p>
                    </div>
                </div>

                <div class="pd-tier-box ${player.tierClassName}">
                    <div class="pd-tier-left">
                        <div class="pd-tier-label">CURRENT TIER</div>
                        <div class="pd-tier-name">
                            <c:out value="${player.displayTierLabel}" />
                        </div>
                    </div>

                    <div class="pd-tier-score">
                        <fmt:formatNumber value="${player.tierScore}" pattern="#,###" />
                        <span>PTS</span>
                    </div>
                </div>

                <div class="pd-manner-box">
                    <div class="pd-manner-icon">🤝</div>

                    <div class="pd-manner-body">
                        <div class="pd-manner-label">매너 점수</div>
                        <div class="pd-manner-value">
                            <c:out value="${player.mannerScore}" />
                            <span>점</span>
                        </div>
                    </div>
                </div>
            </div>


            <!-- 액션 안내 -->
            <div class="pd-panel action">
                <div class="pd-action-title">
                    1:1 채팅
                </div>

                <div class="pd-action-desc">
                    매칭, 팀 가입, 경기 참여 의사를 바로 조율할 수 있습니다.
                </div>

                <div class="pd-action-row">
                    <c:choose>
                        <c:when test="${player.canChat}">
                            <a class="pd-btn primary block"
                               href="${ctx}/user/chat/start.do?targetUserNum=${player.userNum}">
                                1:1 채팅 시작
                            </a>
                        </c:when>

                        <c:otherwise>
                            <button class="pd-btn primary block disabled"
                                    type="button"
                                    disabled>
                                채팅 불가
                            </button>
                        </c:otherwise>
                    </c:choose>

                    <a class="pd-btn ghost block"
                       href="${ctx}/user/player/find.do">
                        다른 선수 보기
                    </a>
                </div>

                <c:if test="${not player.canChat}">
                    <div class="pd-action-warning">
                        본인, 심판, 관리자, 비활성 계정과는 채팅을 시작할 수 없습니다.
                    </div>
                </c:if>
            </div>
        </div>
    </section>
</div>


<script>
(function() {
    window.showReportComingSoon = function() {
        alert('회원 신고 기능은 다음 확장 단계에서 연결합니다.');
    };
})();
</script>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>