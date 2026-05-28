<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>

<%-- COM-RANK-LIST · DB 연동 랭킹 페이지 --%>
<c:set var="pageTitle" value="랭킹" />
<c:set var="activeNav" value="rank" />
<c:set var="pageCss" value="rank-list.css" />
<c:set var="pagingCss" value="paging-util.css" />

<%-- Action에서 값이 안 넘어온 경우 방어 --%>
<c:if test="${empty rankType}">
  <c:set var="rankType" value="player" />
</c:if>

<c:if test="${empty sport}">
  <c:set var="sport" value="all" />
</c:if>

<c:if test="${empty period}">
  <c:set var="period" value="all" />
</c:if>

<c:if test="${empty metric}">
  <c:choose>
    <c:when test="${rankType eq 'team'}">
      <c:set var="metric" value="teamScore" />
    </c:when>
    <c:otherwise>
      <c:set var="metric" value="goal" />
    </c:otherwise>
  </c:choose>
</c:if>

<%-- 현재 탭에 따라 출력 리스트 결정 --%>
<c:choose>
  <c:when test="${rankType eq 'team'}">
    <c:set var="ranks" value="${teamRanks}" />
  </c:when>
  <c:otherwise>
    <c:set var="ranks" value="${playerRanks}" />
  </c:otherwise>
</c:choose>

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="rk-page">

  <%-- LEFT FILTER --%>
  <aside class="rk-sidebar">
    <div class="rk-side-head">
      <div class="rk-kicker">RANK FILTER</div>
      <h2>랭킹 조건</h2>
      <p>완료된 경기 기록을 기준으로 종목, 지표, 기간별 랭킹을 조회합니다.</p>
    </div>

    <form class="rk-filter" method="get" action="${ctx}/com/rank/list.do">
      <input type="hidden" name="type" value="${rankType}">

      <div class="rk-fg">
        <div class="rk-fg-label">
          <span class="rk-dot">●</span>
          종목
        </div>

        <div class="rk-sport-toggle">
          <label class="rk-sp-btn ${sport eq 'all' ? 'on' : ''}">
            <input type="radio" name="sport" value="all" ${sport eq 'all' ? 'checked' : ''}>
            전체
          </label>

          <label class="rk-sp-btn ${sport eq 'soccer' ? 'on' : ''}">
            <input type="radio" name="sport" value="soccer" ${sport eq 'soccer' ? 'checked' : ''}>
            축구
          </label>

          <label class="rk-sp-btn ${sport eq 'futsal' ? 'on' : ''}">
            <input type="radio" name="sport" value="futsal" ${sport eq 'futsal' ? 'checked' : ''}>
            풋살
          </label>
        </div>
      </div>

      <div class="rk-fg">
        <label class="rk-fg-label" for="metric">
          <span class="rk-dot">●</span>
          지표
        </label>

        <select class="rk-select" id="metric" name="metric">
          <c:choose>
            <c:when test="${rankType eq 'team'}">
              <option value="teamScore" ${metric eq 'teamScore' ? 'selected' : ''}>팀점수</option>
              <option value="winRate"   ${metric eq 'winRate' ? 'selected' : ''}>승률</option>
              <option value="goal"      ${metric eq 'goal' ? 'selected' : ''}>총득점</option>
              <option value="avgGoal"   ${metric eq 'avgGoal' ? 'selected' : ''}>평균득점</option>
              <option value="played"    ${metric eq 'played' ? 'selected' : ''}>경기수</option>
            </c:when>

            <c:otherwise>
              <option value="goal"   ${metric eq 'goal' ? 'selected' : ''}>골</option>
              <option value="assist" ${metric eq 'assist' ? 'selected' : ''}>어시스트</option>
              <option value="point"  ${metric eq 'point' ? 'selected' : ''}>득점포인트</option>
              <option value="manner" ${metric eq 'manner' ? 'selected' : ''}>매너</option>
              <option value="mom"    ${metric eq 'mom' ? 'selected' : ''}>MOM 횟수</option>
            </c:otherwise>
          </c:choose>
        </select>
      </div>

      <div class="rk-fg">
        <label class="rk-fg-label" for="period">
          <span class="rk-dot">●</span>
          기간
        </label>

        <select class="rk-select" id="period" name="period">
          <option value="all"     ${period eq 'all' ? 'selected' : ''}>전체</option>
          <option value="quarter" ${period eq 'quarter' ? 'selected' : ''}>이번 분기</option>
          <option value="year"    ${period eq 'year' ? 'selected' : ''}>올해</option>
        </select>
      </div>

      <button type="submit" class="rk-submit">필터 적용</button>
    </form>

    <div class="rk-side-note">
      <strong>집계 기준</strong>
      <span>경기완료 상태의 팀간 매치만 집계합니다.</span>
      <span>개인은 골/어시스트/MOM/매너, 팀은 승률/득점/팀점수를 기준으로 정렬합니다.</span>
    </div>
  </aside>

  <%-- MAIN CONTENT --%>
  <main class="rk-main">

	<section class="rk-hero">
	  <div>
	    <div class="rk-kicker">KICK-TREFF · HONOR ARENA</div>
	    <h1>HALL OF <span>FAME</span></h1>
	    <p>완료된 경기 기록으로 선정되는 KICK-TREFF 명예 랭킹입니다. 골, 어시스트, MOM, 매너, 팀 전적을 기준으로 최고의 선수와 팀을 기록합니다.</p>
	  </div>

      <div class="rk-summary">
        <div class="rk-summary-card">
          <span>현재 탭</span>
          <strong>
            <c:choose>
              <c:when test="${rankType eq 'team'}">팀 랭킹</c:when>
              <c:otherwise>개인 랭킹</c:otherwise>
            </c:choose>
          </strong>
        </div>

        <div class="rk-summary-card">
          <span>조회 지표</span>
          <strong><c:out value="${metricLabel}" /></strong>
        </div>

        <div class="rk-summary-card lime">
          <span>전체 데이터</span>
          <strong>
            <fmt:formatNumber value="${empty totalCount ? 0 : totalCount}" />
          </strong>
        </div>
      </div>
    </section>

    <%-- TYPE TABS --%>
    <div class="rk-tabs">
      <a class="rk-tab ${rankType eq 'player' ? 'on' : ''}"
         href="${ctx}/com/rank/list.do?type=player&sport=${sport}&metric=goal&period=${period}">
        개인 랭킹
      </a>

      <a class="rk-tab ${rankType eq 'team' ? 'on' : ''}"
         href="${ctx}/com/rank/list.do?type=team&sport=${sport}&metric=teamScore&period=${period}">
        팀 랭킹
      </a>
    </div>

	<%-- TOP 3 --%>
	<c:if test="${not empty topRanks}">
	  <div class="rk-honor-title">
	    <div>
	      <span>HONOR PODIUM</span>
	      <strong>
	        <c:choose>
	          <c:when test="${rankType eq 'team'}">최고의 팀</c:when>
	          <c:otherwise>최고의 선수</c:otherwise>
	        </c:choose>
	      </strong>
	    </div>
	    <em>TOP 3</em>
	  </div>
	
	  <section class="rk-podium">
        <c:forEach var="top" items="${topRanks}">
          <article class="rk-podium-card rank-${top.rank}">

            <div class="rk-podium-rank">
              <c:choose>
                <c:when test="${top.rank eq 1}">01</c:when>
                <c:when test="${top.rank eq 2}">02</c:when>
                <c:otherwise>03</c:otherwise>
              </c:choose>
            </div>

            <c:choose>
              <%-- 팀 TOP3 --%>
              <c:when test="${rankType eq 'team'}">

                <c:set var="topClubImg" value="${ctx}/images/default-club.svg" />

                <c:if test="${not empty top.clubPhoto}">
                  <c:choose>
                    <c:when test="${fn:startsWith(top.clubPhoto, '/')}">
                      <c:set var="topClubImg" value="${ctx}${top.clubPhoto}" />
                    </c:when>
                    <c:otherwise>
                      <c:set var="topClubImg" value="${ctx}/${top.clubPhoto}" />
                    </c:otherwise>
                  </c:choose>
                </c:if>

                <a class="rk-podium-profile" href="${ctx}/com/team/detail.do?club_num=${top.clubNum}">
                  <img src="${topClubImg}"
                       alt="팀 로고"
                       onerror="this.onerror=null;this.src='${ctx}/images/default-club.svg';">
                </a>

                <a class="rk-podium-name" href="${ctx}/com/team/detail.do?club_num=${top.clubNum}">
                  <c:out value="${top.clubName}" />
                </a>

                <div class="rk-podium-sub">
                  <c:out value="${empty top.region ? '지역 미설정' : top.region}" />
                  ·
                  <c:out value="${top.tierLabel}" />
                </div>
              </c:when>

              <%-- 개인 TOP3 --%>
              <c:otherwise>

                <c:set var="topProfileImg" value="${ctx}/images/default-profile.svg" />

                <c:if test="${not empty top.profileImage}">
                  <c:choose>
                    <c:when test="${fn:startsWith(top.profileImage, '/')}">
                      <c:set var="topProfileImg" value="${ctx}${top.profileImage}" />
                    </c:when>
                    <c:otherwise>
                      <c:set var="topProfileImg" value="${ctx}/${top.profileImage}" />
                    </c:otherwise>
                  </c:choose>
                </c:if>

                <a class="rk-podium-profile" href="${ctx}/user/player/detail.do?userNum=${top.userNum}">
                  <img src="${topProfileImg}"
                       alt="프로필"
                       onerror="this.onerror=null;this.src='${ctx}/images/default-profile.svg';">
                </a>

                <a class="rk-podium-name" href="${ctx}/user/player/detail.do?userNum=${top.userNum}">
                  <c:out value="${top.nickname}" />
                </a>

                <div class="rk-podium-sub">
                  <c:out value="${empty top.clubName ? '무소속' : top.clubName}" />
                  ·
                  <c:out value="${top.tierLabel}" />
                </div>
              </c:otherwise>
            </c:choose>

            <div class="rk-podium-score">
              <fmt:formatNumber value="${top.metricValue}" maxFractionDigits="2" />
              <c:if test="${rankType eq 'team' and metric eq 'winRate'}">%</c:if>
            </div>

          </article>
        </c:forEach>
      </section>
    </c:if>

		<%-- MY RANK --%>
		<c:if test="${rankType eq 'player' and not empty sessionScope.loginUser}">
		
		  <%-- 
		    로그인 세션의 nickname이 비어 있을 수 있어서
		    myRank.nickname → sessionScope.user_id → 회원 순서로 fallback 처리
		  --%>
		  <c:set var="myDisplayNickname" value="${sessionScope.loginUser.nickname}" />
		
		  <c:if test="${empty myDisplayNickname and not empty myRank.nickname}">
		    <c:set var="myDisplayNickname" value="${myRank.nickname}" />
		  </c:if>
		
		  <c:if test="${empty myDisplayNickname and not empty sessionScope.user_id}">
		    <c:set var="myDisplayNickname" value="${sessionScope.user_id}" />
		  </c:if>
		
		  <c:if test="${empty myDisplayNickname}">
		    <c:set var="myDisplayNickname" value="회원" />
		  </c:if>
		
		  <section class="rk-my-card rk-my-card-v2">
	
	    <div class="rk-my-info">
	      <div class="rk-my-label">내 랭킹 요약</div>
	
		<strong class="rk-my-title">
		  <c:out value="${myDisplayNickname}" />님의 현재 기록
		</strong>
	
	      <p class="rk-my-desc">
	        <c:choose>
	          <c:when test="${not empty myRank}">
	            현재 <b><c:out value="${metricLabel}" /></b> 기준으로
	            전체 선수 중 <b><c:out value="${myRank.rank}" />위</b>입니다.
	          </c:when>
	          <c:otherwise>
	            아직 <b><c:out value="${metricLabel}" /></b> 기준으로 집계된 기록이 없습니다.
	            경기 기록이 등록되면 자동으로 반영됩니다.
	          </c:otherwise>
	        </c:choose>
	      </p>
	    </div>
	
	    <div class="rk-my-rank-box">
	      <span class="rk-my-rank-caption">현재 순위</span>
	
	      <div class="rk-my-rank">
	        <c:choose>
	          <c:when test="${not empty myRank}">
	            <c:out value="${myRank.rank}" />
	          </c:when>
	          <c:otherwise>-</c:otherwise>
	        </c:choose>
	        <span>위</span>
	      </div>
	    </div>
	
	    <a class="rk-my-stat-link" href="${ctx}/user/mypage/stats.do">
	      <span>내 스탯 보기</span>
	      <em>상세 기록 확인 →</em>
	    </a>
	
	  </section>
	</c:if>

    <%-- TABLE --%>
    <section class="rk-table-panel">
      <div class="rk-table-head">
		  <div>
		    <div class="rk-table-kicker">
		      <c:out value="${sportLabel}" />·<c:out value="${fn:replace(periodLabel, ' ', '')}" />·<c:out value="${metricLabel}" />
		    </div>
		
		    <h2>
		      <c:choose>
		        <c:when test="${rankType eq 'team'}">팀 랭킹</c:when>
		        <c:otherwise>개인 랭킹</c:otherwise>
		      </c:choose>
		    </h2>
		  </div>
		</div>

      <div class="rk-table-wrap">
        <c:choose>

          <%-- 데이터 없음 --%>
          <c:when test="${empty ranks}">
            <div class="rk-empty">
              <div class="rk-empty-ball">⚽</div>
              <strong>랭킹 데이터가 없습니다</strong>
              <p>경기 결과와 선수 기록이 등록되면 이곳에 자동으로 표시됩니다.</p>
              <a href="${ctx}/com/match/list.do">매치 보러가기</a>
            </div>
          </c:when>

          <%-- 팀 랭킹 테이블 --%>
          <c:when test="${rankType eq 'team'}">
            <table class="rk-table">
              <thead>
                <tr>
                  <th class="c-rank">순위</th>
                  <th>팀</th>
                  <th class="c-region">지역</th>
                  <th class="c-small">팀원</th>
                  <th class="c-small">전적</th>
                  <th class="c-score">지표</th>
                  <th class="c-avg">승률</th>
                </tr>
              </thead>

              <tbody>
                <c:forEach var="t" items="${ranks}">
                  <tr class="${t.rank le 3 ? 'top-row' : ''}">

                    <td class="c-rank">
                      <span class="rank-num ${t.rank le 3 ? 'top' : ''}">
                        <c:out value="${t.rank}" />
                      </span>
                    </td>

                    <td>
                      <c:set var="teamImg" value="${ctx}/images/default-club.svg" />

                      <c:if test="${not empty t.clubPhoto}">
                        <c:choose>
                          <c:when test="${fn:startsWith(t.clubPhoto, '/')}">
                            <c:set var="teamImg" value="${ctx}${t.clubPhoto}" />
                          </c:when>
                          <c:otherwise>
                            <c:set var="teamImg" value="${ctx}/${t.clubPhoto}" />
                          </c:otherwise>
                        </c:choose>
                      </c:if>

                      <a class="rk-team" href="${ctx}/com/team/detail.do?club_num=${t.clubNum}">
                        <img class="team-logo-img"
                             src="${teamImg}"
                             alt="팀 로고"
                             onerror="this.onerror=null;this.src='${ctx}/images/default-club.svg';">

                        <span>
                          <strong><c:out value="${t.clubName}" /></strong>
                          <em><c:out value="${t.tierLabel}" /></em>
                        </span>
                      </a>
                    </td>

                    <td class="c-region">
                      <c:out value="${empty t.region ? '-' : t.region}" />
                    </td>

                    <td class="c-small">
                      <fmt:formatNumber value="${t.memberCount}" />
                    </td>

                    <td class="c-small">
                      <c:out value="${t.winCount}" />승
                      <c:out value="${t.drawCount}" />무
                      <c:out value="${t.loseCount}" />패
                    </td>

                    <td class="c-score">
                      <fmt:formatNumber value="${t.metricValue}" maxFractionDigits="2" />
                      <c:if test="${metric eq 'winRate'}">%</c:if>
                    </td>

                    <td class="c-avg ${t.winRate ge 70 ? 'hi' : ''}">
                      <fmt:formatNumber value="${t.winRate}" maxFractionDigits="1" />%
                    </td>

                  </tr>
                </c:forEach>
              </tbody>
            </table>
          </c:when>

          <%-- 개인 랭킹 테이블 --%>
          <c:otherwise>
            <table class="rk-table">
              <thead>
                <tr>
                  <th class="c-rank">순위</th>
                  <th>선수</th>
                  <th class="c-club">소속팀</th>
                  <th class="c-tier">티어</th>
                  <th class="c-small">경기</th>
                  <th class="c-score">지표</th>
                  <th class="c-avg">평균</th>
                </tr>
              </thead>

              <tbody>
                <c:forEach var="p" items="${ranks}">
                  <tr class="${p.rank le 3 ? 'top-row' : ''} ${not empty myRank and myRank.userNum eq p.userNum ? 'me' : ''}">

                    <td class="c-rank">
                      <span class="rank-num ${p.rank le 3 ? 'top' : ''}">
                        <c:out value="${p.rank}" />
                      </span>
                    </td>

                    <td>
                      <a class="rk-player" href="${ctx}/user/player/detail.do?userNum=${p.userNum}">

                        <c:choose>
                          <c:when test="${not empty p.profileImage}">
                            <c:set var="playerImg" value="${ctx}/images/default-profile.svg" />

                            <c:choose>
                              <c:when test="${fn:startsWith(p.profileImage, '/')}">
                                <c:set var="playerImg" value="${ctx}${p.profileImage}" />
                              </c:when>
                              <c:otherwise>
                                <c:set var="playerImg" value="${ctx}/${p.profileImage}" />
                              </c:otherwise>
                            </c:choose>

                            <img class="player-av-img"
                                 src="${playerImg}"
                                 alt="프로필"
                                 onerror="this.onerror=null;this.src='${ctx}/images/default-profile.svg';">
                          </c:when>

                          <c:otherwise>
                            <span class="player-av ${p.rank eq 1 ? 'lime' : ''}">
                              <c:choose>
                                <c:when test="${not empty p.initial}">
                                  <c:out value="${p.initial}" />
                                </c:when>
                                <c:when test="${not empty p.nickname}">
                                  <c:out value="${fn:substring(p.nickname, 0, 1)}" />
                                </c:when>
                                <c:otherwise>?</c:otherwise>
                              </c:choose>
                            </span>
                          </c:otherwise>
                        </c:choose>

                        <strong><c:out value="${p.nickname}" /></strong>
                      </a>
                    </td>

                    <td class="c-club">
                      <c:out value="${empty p.clubName ? '무소속' : p.clubName}" />
                    </td>

                    <td class="c-tier">
                      <span class="tier-badge ${p.tierClassName}">
                        <c:out value="${empty p.tierLabel ? 'UNRANKED' : p.tierLabel}" />
                      </span>
                    </td>

                    <td class="c-small">
                      <fmt:formatNumber value="${p.playedCount}" />
                    </td>

                    <td class="c-score">
                      <fmt:formatNumber value="${p.metricValue}" maxFractionDigits="2" />
                    </td>

                    <td class="c-avg ${p.average ge 0.45 ? 'hi' : ''}">
                      <fmt:formatNumber value="${p.average}" maxFractionDigits="2" />
                    </td>

                  </tr>
                </c:forEach>
              </tbody>
            </table>
          </c:otherwise>

        </c:choose>
      </div>

      <c:if test="${not empty pagingHtml}">
        <div class="rk-pager-wrap">
          ${pagingHtml}
        </div>
      </c:if>
    </section>
  </main>
</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>