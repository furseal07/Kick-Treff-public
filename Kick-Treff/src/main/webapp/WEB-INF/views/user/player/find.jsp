<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<%--
  사용자 대시보드 - 선수 찾기 화면

  URL:
  /user/player/find.do

  Action에서 전달받는 값:
  - players
  - summary
  - totalCount
  - currentPage
  - totalPage
  - startPage
  - endPage
  - pageNumbers
  - queryBase
  - pKeyword
  - pPosition
  - pTier
  - pClubStatus
  - pSort
  - loginUserNum
--%>

<c:set var="pageTitle" value="선수 찾기" />
<c:set var="useSidebar" value="user" />
<c:set var="activeSide" value="player-find" />
<c:set var="pageCss" value="player-find.css" />
<c:set var="ctx" value="${pageContext.request.contextPath}" />

<%@ include file="/WEB-INF/views/common/header_dashboard.jsp" %>

<div class="player-find-page">

    <!-- 상단 히어로 -->
    <section class="pf-hero">
        <div class="pf-hero-copy">
            <div class="pf-eyebrow">USER DASHBOARD · PLAYER FINDER</div>

            <h1 class="pf-title">
                선수 <span>찾기</span>
            </h1>

            <p class="pf-desc">
                포지션, 티어, 소속팀 기준으로 함께 뛸 선수를 찾고
                프로필 또는 1:1 채팅으로 바로 연결합니다.
            </p>
        </div>

        <div class="pf-hero-stats">
            <div class="pf-stat-card">
                <div class="pf-stat-label">TOTAL</div>
                <div class="pf-stat-value">
                    <c:out value="${summary.totalPlayerCount}" />
                </div>
                <div class="pf-stat-desc">검색 가능 선수</div>
            </div>

            <div class="pf-stat-card on">
                <div class="pf-stat-label">CLUB</div>
                <div class="pf-stat-value">
                    <c:out value="${summary.clubPlayerCount}" />
                </div>
                <div class="pf-stat-desc">소속 선수</div>
            </div>

            <div class="pf-stat-card">
                <div class="pf-stat-label">FREE</div>
                <div class="pf-stat-value">
                    <c:out value="${summary.freePlayerCount}" />
                </div>
                <div class="pf-stat-desc">무소속 선수</div>
            </div>

            <div class="pf-stat-card">
                <div class="pf-stat-label">LEADER</div>
                <div class="pf-stat-value">
                    <c:out value="${summary.leaderCount}" />
                </div>
                <div class="pf-stat-desc">클럽장</div>
            </div>
        </div>
    </section>


    <!-- 포지션 요약 -->
    <section class="pf-position-summary">
        <button type="button"
                class="pf-pos-card ${empty pPosition ? 'on' : ''}"
                onclick="setPlayerQuery('position', '')">
            <span class="pf-pos-name">ALL</span>
            <span class="pf-pos-count">
                <c:out value="${summary.totalPlayerCount}" />
            </span>
        </button>

        <button type="button"
                class="pf-pos-card ${pPosition eq 'GK' ? 'on' : ''}"
                onclick="setPlayerQuery('position', 'GK')">
            <span class="pf-pos-name">GK</span>
            <span class="pf-pos-count">
                <c:out value="${summary.gkCount}" />
            </span>
        </button>

        <button type="button"
                class="pf-pos-card ${pPosition eq 'DF' ? 'on' : ''}"
                onclick="setPlayerQuery('position', 'DF')">
            <span class="pf-pos-name">DF</span>
            <span class="pf-pos-count">
                <c:out value="${summary.dfCount}" />
            </span>
        </button>

        <button type="button"
                class="pf-pos-card ${pPosition eq 'MF' ? 'on' : ''}"
                onclick="setPlayerQuery('position', 'MF')">
            <span class="pf-pos-name">MF</span>
            <span class="pf-pos-count">
                <c:out value="${summary.mfCount}" />
            </span>
        </button>

        <button type="button"
                class="pf-pos-card ${pPosition eq 'FW' ? 'on' : ''}"
                onclick="setPlayerQuery('position', 'FW')">
            <span class="pf-pos-name">FW</span>
            <span class="pf-pos-count">
                <c:out value="${summary.fwCount}" />
            </span>
        </button>
    </section>


    <!-- 검색 / 필터 / 정렬 -->
    <section class="pf-toolbar">

        <form class="pf-search" method="get" action="${ctx}/user/player/find.do">
            <input type="hidden" name="position" value="<c:out value='${pPosition}' />">
            <input type="hidden" name="tier" value="<c:out value='${pTier}' />">
            <input type="hidden" name="clubStatus" value="<c:out value='${pClubStatus}' />">
            <input type="hidden" name="sort" value="<c:out value='${pSort}' />">

            <input class="pf-search-input"
                   type="text"
                   name="keyword"
                   value="<c:out value='${pKeyword}' />"
                   placeholder="닉네임, 아이디, 클럽명 검색">

            <button class="pf-search-btn" type="submit">
                SEARCH
            </button>
        </form>


        <div class="pf-filter-block">
            <div class="pf-filter-label">티어</div>

            <div class="pf-filter-row">
                <button type="button"
                        class="pf-filter ${empty pTier ? 'on' : ''}"
                        onclick="setPlayerQuery('tier', '')">
                    전체
                </button>

                <button type="button"
                        class="pf-filter ${pTier eq 'UNRANKED' ? 'on' : ''}"
                        onclick="setPlayerQuery('tier', 'UNRANKED')">
                    미배치
                </button>

                <button type="button"
                        class="pf-filter ${pTier eq 'BRONZE' ? 'on' : ''}"
                        onclick="setPlayerQuery('tier', 'BRONZE')">
                    브론즈
                </button>

                <button type="button"
                        class="pf-filter ${pTier eq 'SILVER' ? 'on' : ''}"
                        onclick="setPlayerQuery('tier', 'SILVER')">
                    실버
                </button>

                <button type="button"
                        class="pf-filter ${pTier eq 'GOLD' ? 'on' : ''}"
                        onclick="setPlayerQuery('tier', 'GOLD')">
                    골드
                </button>

                <button type="button"
                        class="pf-filter ${pTier eq 'PLATINUM' ? 'on' : ''}"
                        onclick="setPlayerQuery('tier', 'PLATINUM')">
                    플래티넘
                </button>

                <button type="button"
                        class="pf-filter ${pTier eq 'DIAMOND' ? 'on' : ''}"
                        onclick="setPlayerQuery('tier', 'DIAMOND')">
                    다이아
                </button>
            </div>
        </div>


        <div class="pf-filter-block">
            <div class="pf-filter-label">소속 / 정렬</div>

            <div class="pf-filter-row">
                <button type="button"
                        class="pf-filter ${pClubStatus eq 'all' ? 'on' : ''}"
                        onclick="setPlayerQuery('clubStatus', 'all')">
                    전체
                </button>

                <button type="button"
                        class="pf-filter ${pClubStatus eq 'club' ? 'on' : ''}"
                        onclick="setPlayerQuery('clubStatus', 'club')">
                    소속
                </button>

                <button type="button"
                        class="pf-filter ${pClubStatus eq 'free' ? 'on' : ''}"
                        onclick="setPlayerQuery('clubStatus', 'free')">
                    무소속
                </button>

                <span class="pf-filter-sep"></span>

                <button type="button"
                        class="pf-filter ${pSort eq 'latest' ? 'on' : ''}"
                        onclick="setPlayerQuery('sort', 'latest')">
                    최신순
                </button>

                <button type="button"
                        class="pf-filter ${pSort eq 'name' ? 'on' : ''}"
                        onclick="setPlayerQuery('sort', 'name')">
                    닉네임순
                </button>

                <button type="button"
                        class="pf-filter ${pSort eq 'tier' ? 'on' : ''}"
                        onclick="setPlayerQuery('sort', 'tier')">
                    티어순
                </button>

                <button type="button"
                        class="pf-filter ${pSort eq 'goal' ? 'on' : ''}"
                        onclick="setPlayerQuery('sort', 'goal')">
                    골순
                </button>
            </div>
        </div>
    </section>


    <!-- 결과 헤더 -->
    <section class="pf-result-head">
        <div>
            <h2 class="pf-result-title">선수 목록</h2>
            <p class="pf-result-desc">
                조회 결과
                <strong><c:out value="${totalCount}" /></strong>명

                <c:if test="${not empty pKeyword}">
                    · 검색어
                    <strong>“<c:out value="${pKeyword}" />”</strong>
                </c:if>
            </p>
        </div>

        <a class="pf-reset" href="${ctx}/user/player/find.do">
            필터 초기화
        </a>
    </section>


    <!-- 선수 목록 -->
    <section class="pf-list-panel">

        <c:choose>
            <c:when test="${empty players}">
                <div class="pf-empty">
                    <div class="pf-empty-icon">👥</div>

                    <div class="pf-empty-title">
                        검색 결과가 없습니다
                    </div>

                    <div class="pf-empty-desc">
                        검색어를 줄이거나 포지션, 티어, 소속 필터를 변경해보세요.
                    </div>

                    <a class="pf-empty-btn" href="${ctx}/user/player/find.do">
                        전체 선수 보기
                    </a>
                </div>
            </c:when>

            <c:otherwise>
                <div class="pf-grid">

                    <c:forEach var="player" items="${players}">
                        <article class="pf-card">

                            <div class="pf-card-top">

                                <!-- 프로필 -->
                                <div class="pf-avatar-wrap">
								    <c:choose>
								        <c:when test="${not empty player.profileImage}">
								
								            <c:choose>
								                <%-- 외부 URL --%>
								                <c:when test="${fn:startsWith(player.profileImage, 'http://') or fn:startsWith(player.profileImage, 'https://')}">
								                    <c:set var="playerProfileSrc" value="${player.profileImage}" />
								                </c:when>
								
								                <%-- /upload/a.png, /uploads/profile/a.png --%>
								                <c:when test="${fn:startsWith(player.profileImage, '/')}">
								                    <c:set var="playerProfileSrc" value="${ctx}${player.profileImage}" />
								                </c:when>
								
								                <%-- upload/a.png, uploads/profile/a.png --%>
								                <c:when test="${fn:startsWith(player.profileImage, 'upload/') or fn:startsWith(player.profileImage, 'uploads/')}">
								                    <c:set var="playerProfileSrc" value="${ctx}/${player.profileImage}" />
								                </c:when>
								
								                <%-- 파일명만 있는 경우 --%>
								                <c:otherwise>
								                    <c:set var="playerProfileSrc" value="${ctx}/upload/${player.profileImage}" />
								                </c:otherwise>
								            </c:choose>
								
								            <img class="pf-avatar"
								                 src="${playerProfileSrc}"
								                 alt="선수 프로필"
								                 onerror="this.parentElement.insertAdjacentHTML('afterbegin','<div class=&quot;pf-avatar pf-avatar-default&quot;>👤</div>');this.remove();">
								
								        </c:when>
								
								        <c:otherwise>
								            <div class="pf-avatar pf-avatar-default">
								                <c:out value="${player.initial}" />
								            </div>
								        </c:otherwise>
								    </c:choose>
								
								    <c:if test="${player.chatAvailable}">
								        <span class="pf-avatar-dot"></span>
								    </c:if>
								</div>


                                <!-- 기본 정보 -->
                                <div class="pf-info">
                                    <div class="pf-name-row">
                                        <h3 class="pf-name">
                                            <c:out value="${player.nickname}" />
                                        </h3>

                                        <c:choose>
                                            <c:when test="${player.clubLeader}">
                                                <span class="pf-role-badge leader">LDR</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="pf-role-badge user">USR</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </div>

                                    <div class="pf-id">
                                        @<c:out value="${player.loginId}" />
                                    </div>

                                    <div class="pf-tags">
                                        <span class="pf-tier ${player.tierClassName}">
                                            <c:out value="${player.displayTierLabel}" />
                                        </span>

                                        <span class="pf-tag position">
                                            <c:out value="${player.positionText}" />
                                        </span>

                                        <span class="pf-tag club ${player.hasClub ? '' : 'free'}">
                                            <c:out value="${player.displayClubName}" />
                                        </span>
                                    </div>
                                </div>
                            </div>


                            <!-- 클럽 정보 -->
                            <div class="pf-club-box">
                                <div class="pf-club-label">CLUB</div>

                                <div class="pf-club-main">
                                    <c:choose>
                                        <c:when test="${player.hasClub}">
                                            <c:choose>
                                                <c:when test="${not empty player.clubPhoto}">

												    <c:choose>
												        <%-- 외부 URL --%>
												        <c:when test="${fn:startsWith(player.clubPhoto, 'http://') or fn:startsWith(player.clubPhoto, 'https://')}">
												            <c:set var="playerClubPhotoSrc" value="${player.clubPhoto}" />
												        </c:when>
												
												        <%-- /upload/a.png, /uploads/club/a.png --%>
												        <c:when test="${fn:startsWith(player.clubPhoto, '/')}">
												            <c:set var="playerClubPhotoSrc" value="${ctx}${player.clubPhoto}" />
												        </c:when>
												
												        <%-- upload/a.png, uploads/club/a.png --%>
												        <c:when test="${fn:startsWith(player.clubPhoto, 'upload/') or fn:startsWith(player.clubPhoto, 'uploads/')}">
												            <c:set var="playerClubPhotoSrc" value="${ctx}/${player.clubPhoto}" />
												        </c:when>
												
												        <%-- 파일명만 있는 경우 --%>
												        <c:otherwise>
												            <c:set var="playerClubPhotoSrc" value="${ctx}/upload/${player.clubPhoto}" />
												        </c:otherwise>
												    </c:choose>
												
												    <img class="pf-club-logo"
												         src="${playerClubPhotoSrc}"
												         alt="클럽 로고"
												         onerror="this.parentElement.innerHTML='<div class=&quot;pf-club-logo pf-club-logo-default&quot;>FC</div>';">
												
												</c:when>

                                                <c:otherwise>
                                                    <div class="pf-club-logo pf-club-logo-default">
                                                        FC
                                                    </div>
                                                </c:otherwise>
                                            </c:choose>

                                            <div class="pf-club-text">
                                                <div class="pf-club-name">
                                                    <c:out value="${player.clubName}" />
                                                </div>

                                                <div class="pf-club-sub">
                                                    입단일
                                                    <c:choose>
                                                        <c:when test="${not empty player.clubJoinedLabel}">
                                                            <c:out value="${player.clubJoinedLabel}" />
                                                        </c:when>
                                                        <c:otherwise>-</c:otherwise>
                                                    </c:choose>
                                                </div>
                                            </div>
                                        </c:when>

                                        <c:otherwise>
                                            <div class="pf-club-logo pf-club-logo-default free">
                                                —
                                            </div>

                                            <div class="pf-club-text">
                                                <div class="pf-club-name">
                                                    무소속 선수
                                                </div>

                                                <div class="pf-club-sub">
                                                    팀 가입 또는 매칭 가능성이 높습니다.
                                                </div>
                                            </div>
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                            </div>


                            <!-- 스탯 -->
                            <div class="pf-stats">
                                <div class="pf-stat">
                                    <div class="pf-stat-num">
                                        <c:out value="${player.matchCount}" />
                                    </div>
                                    <div class="pf-stat-text">경기</div>
                                </div>

                                <div class="pf-stat">
                                    <div class="pf-stat-num goal">
                                        <c:out value="${player.goalCount}" />
                                    </div>
                                    <div class="pf-stat-text">골</div>
                                </div>

                                <div class="pf-stat">
                                    <div class="pf-stat-num assist">
                                        <c:out value="${player.assistCount}" />
                                    </div>
                                    <div class="pf-stat-text">어시</div>
                                </div>

                                <div class="pf-stat">
                                    <div class="pf-stat-num mom">
                                        <c:out value="${player.momCount}" />
                                    </div>
                                    <div class="pf-stat-text">MOM</div>
                                </div>
                            </div>


                            <!-- 추가 정보 -->
                            <div class="pf-card-meta">
                                <span>
                                    매너 점수
                                    <strong><c:out value="${player.mannerScore}" /></strong>
                                </span>

                                <span>
                                    가입일
                                    <strong>
                                        <c:choose>
                                            <c:when test="${not empty player.createdAtLabel}">
                                                <c:out value="${player.createdAtLabel}" />
                                            </c:when>
                                            <c:otherwise>-</c:otherwise>
                                        </c:choose>
                                    </strong>
                                </span>
                            </div>


                            <!-- 액션 -->
                            <div class="pf-actions">
                                <%--
                                  다음 단계에서 선수 상세 화면을 만들면 아래 href를 상세 페이지로 연결한다.
                                  예정 URL:
                                  /user/player/detail.do?userNum=...
                                --%>
                                <a class="pf-btn ghost"
								   href="${ctx}/user/player/detail.do?userNum=${player.userNum}">
								    프로필
								</a>

                                <%--
                                  20단계에서 ChatStartAction을 만들면 실제로 동작한다.
                                  예정 URL:
                                  /user/chat/start.do?targetUserNum=...
                                --%>
                                <c:choose>
                                    <c:when test="${player.chatAvailable}">
										<a class="pf-btn primary"
										   href="${ctx}/user/chat/start.do?targetUserNum=${player.userNum}">
										    1:1 채팅
										</a>
                                    </c:when>

                                    <c:otherwise>
                                        <button class="pf-btn primary disabled"
                                                type="button"
                                                disabled>
                                            채팅 불가
                                        </button>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                        </article>
                    </c:forEach>

                </div>
            </c:otherwise>
        </c:choose>


        <!-- 페이징 -->
        <c:if test="${totalPage > 1}">
            <div class="pf-paging">

                <c:if test="${startPage > 1}">
                    <a class="pf-page-btn"
                       href="${ctx}/user/player/find.do?pageNum=${startPage - 1}&${queryBase}">
                        ‹
                    </a>
                </c:if>

                <c:forEach var="p" items="${pageNumbers}">
                    <a class="pf-page-btn ${p == currentPage ? 'on' : ''}"
                       href="${ctx}/user/player/find.do?pageNum=${p}&${queryBase}">
                        <c:out value="${p}" />
                    </a>
                </c:forEach>

                <c:if test="${endPage < totalPage}">
                    <a class="pf-page-btn"
                       href="${ctx}/user/player/find.do?pageNum=${endPage + 1}&${queryBase}">
                        ›
                    </a>
                </c:if>

            </div>
        </c:if>

    </section>
</div>


<script>
(function() {
    window.setPlayerQuery = function(key, value) {
        var params = new URLSearchParams(window.location.search);

        if (value === null || value === undefined || value === '' || value === 'all') {
            params.delete(key);
        } else {
            params.set(key, value);
        }

        // 필터/정렬 변경 시 1페이지부터 다시 조회
        params.delete('pageNum');

        var query = params.toString();

        if (query.length > 0) {
            location.href = '${ctx}/user/player/find.do?' + query;
        } else {
            location.href = '${ctx}/user/player/find.do';
        }
    };

    window.showComingSoon = function(message) {
        alert(message);
    };
})();
</script>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>