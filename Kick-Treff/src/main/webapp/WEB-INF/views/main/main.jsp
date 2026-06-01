<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<%--
  ════════════════════════════════════════════════════════════════
   COM-MAIN · com/main.jsp
   메인 페이지 (랜딩, 풀폭 1280)
   URL: /com/main.do

   섹션:
     1. HERO        — 큰 제목 + 지난 매치 결과 + 통계 (좌:타이틀 / 우:위젯)
     2. RANKING     — TOP 10 + 경기 일정 (좌 30 / 우 70)
  ════════════════════════════════════════════════════════════════
--%>
<c:set var="pageTitle" value="홈" />
<c:set var="activeNav" value="home" />
<c:set var="pageCss" value="main.css?v=8" />

<%-- 메인 화면 전용 비율 적용용 클래스 --%>
<c:set var="bodyClass" value="page-main" />
<c:set var="mainClass" value="kt-main--home" />

<c:set var="pOption"
	value="${empty selectedRankingOption ? 'goal' : selectedRankingOption}" />
<c:set var="MainOption"
	value="${empty selectedRankingMode ? 'individual' : selectedRankingMode}" />

<%@ include file="/WEB-INF/views/common/header.jsp"%>
<div class="mp-page">

	<%-- ══════════════════════════════════════════════════════════════
       1. HERO 영역
       ══════════════════════════════════════════════════════════════ --%>
	<section class="mp-hero">

		<%-- 회전 축구공 배경 (카드 뒤에 배치) --%>
		<canvas id="ktBall" class="kt-ball" width="520" height="520"
			role="img" aria-label="회전하는 축구공"></canvas>

		<%-- 좌측: 빅 타이틀 + CTA --%>
		<div class="mp-hero-left">
			<div class="mp-hero-eyebrow">
				<span class="dash"></span> 아마추어 · 축구 · 풋살 플랫폼
			</div>
			<h1 class="mp-hero-title">
				<span class="mp-line"><span class="hl">FOOTBALL</span></span> <span
					class="mp-line"><span class="hl">MATCHING</span></span> <span
					class="mp-line">PLATFORM</span>
			</h1>
			<p class="mp-hero-desc">
				팀 생성부터 매칭, 경기 기록, 랭킹까지.<br> 아마추어 축구의 모든 것을 하나의 플랫폼에서.
			</p>
			<div class="mp-hero-ctas">

				<c:choose>
					<%-- 비로그인 상태 --%>
					<c:when test="${empty sessionScope.loginUser}">
						<a class="mp-btn-start" href="${ctx}/users/loginUserForm.do"
							onclick="alert('로그인 후 이용 가능합니다.');"> ▶ &nbsp;시작하기 </a>
					</c:when>

					<%-- 로그인 상태 --%>
					<c:otherwise>
						<a class="mp-btn-start" href="${ctx}/com/match/list.do"> ▶
							&nbsp;시작하기 </a>
					</c:otherwise>
				</c:choose>
				<a class="mp-btn-about" href="${ctx}/com/about.do"> 서비스 소개 </a>
			</div>
		</div>

		<%-- 우측: 지난 매치 위젯 + 통계 --%>
		<div class="mp-hero-right">

			<%-- 지난 MATCH 결과 --%>
			<%-- 지난 MATCH 결과 캐러셀 --%>
			<div class="mp-last-match mp-carousel-wrap">
				<div class="mp-lm-header">
					<span class="mp-lm-icon">🏆</span> <span class="mp-lm-title">지난
						MATCH 결과</span>
					<div class="mp-carousel-nav">
						<button class="mp-carousel-btn" id="carouselPrev" aria-label="이전">&#8249;</button>
						<span class="mp-carousel-indicator" id="carouselIndicator"></span>
						<button class="mp-carousel-btn" id="carouselNext" aria-label="다음">&#8250;</button>
					</div>
				</div>

				<div class="mp-carousel-viewport">
					<div class="mp-carousel-track" id="carouselTrack">

						<c:forEach var="lm" items="${lastMatchList}">
							<div class="mp-carousel-slide">
								<div class="mp-lm-body">

									<%-- 홈팀 --%>
									<div class="mp-lm-team">
										<div class="mp-lm-tn">
											<c:out value="${lm.homeClubName}" />
										</div>
										<div class="mp-lm-logo">
											<c:choose>
												<c:when test="${not empty lm.homeLogo}">
													<c:set var="hLogo" value="${lm.homeLogo}" />
													<c:choose>
														<c:when
															test="${fn:startsWith(hLogo, 'http://') or fn:startsWith(hLogo, 'https://')}">
															<img src="${hLogo}" alt="홈팀 로고"
																style="width: 100%; height: 100%; border-radius: 50%; object-fit: cover;"
																onerror="this.parentElement.textContent='⚽';">
														</c:when>
														<c:when test="${fn:startsWith(hLogo, '/')}">
															<img src="${ctx}${hLogo}" alt="홈팀 로고"
																style="width: 100%; height: 100%; border-radius: 50%; object-fit: cover;"
																onerror="this.parentElement.textContent='⚽';">
														</c:when>
														<c:when
															test="${fn:startsWith(hLogo, 'upload/') or fn:startsWith(hLogo, 'uploads/')}">
															<img src="${ctx}/${hLogo}" alt="홈팀 로고"
																style="width: 100%; height: 100%; border-radius: 50%; object-fit: cover;"
																onerror="this.parentElement.textContent='⚽';">
														</c:when>
														<c:when
															test="${fn:endsWith(fn:toLowerCase(hLogo), '.jpg')
                                  or fn:endsWith(fn:toLowerCase(hLogo), '.jpeg')
                                  or fn:endsWith(fn:toLowerCase(hLogo), '.png')
                                  or fn:endsWith(fn:toLowerCase(hLogo), '.gif')
                                  or fn:endsWith(fn:toLowerCase(hLogo), '.webp')}">
															<img src="${ctx}/upload/${hLogo}" alt="홈팀 로고"
																style="width: 100%; height: 100%; border-radius: 50%; object-fit: cover;"
																onerror="this.parentElement.textContent='⚽';">
														</c:when>
														<c:otherwise>
															<c:out value="${hLogo}" />
														</c:otherwise>
													</c:choose>
												</c:when>
												<c:otherwise>⚽</c:otherwise>
											</c:choose>
										</div>
									</div>

									<%-- 스코어 --%>
									<div class="mp-lm-score">
										<span class="mp-lm-num">${lm.homeScore}</span> <span
											class="mp-lm-sep">:</span> <span class="mp-lm-num">${lm.awayScore}</span>
									</div>

									<%-- 어웨이팀 --%>
									<div class="mp-lm-team">
										<div class="mp-lm-tn">
											<c:out value="${lm.awayClubName}" />
										</div>
										<div class="mp-lm-logo">
											<c:choose>
												<c:when test="${not empty lm.awayLogo}">
													<c:set var="aLogo" value="${lm.awayLogo}" />
													<c:choose>
														<c:when
															test="${fn:startsWith(aLogo, 'http://') or fn:startsWith(aLogo, 'https://')}">
															<img src="${aLogo}" alt="어웨이팀 로고"
																style="width: 100%; height: 100%; border-radius: 50%; object-fit: cover;"
																onerror="this.parentElement.textContent='⚽';">
														</c:when>
														<c:when test="${fn:startsWith(aLogo, '/')}">
															<img src="${ctx}${aLogo}" alt="어웨이팀 로고"
																style="width: 100%; height: 100%; border-radius: 50%; object-fit: cover;"
																onerror="this.parentElement.textContent='⚽';">
														</c:when>
														<c:when
															test="${fn:startsWith(aLogo, 'upload/') or fn:startsWith(aLogo, 'uploads/')}">
															<img src="${ctx}/${aLogo}" alt="어웨이팀 로고"
																style="width: 100%; height: 100%; border-radius: 50%; object-fit: cover;"
																onerror="this.parentElement.textContent='⚽';">
														</c:when>
														<c:when
															test="${fn:endsWith(fn:toLowerCase(aLogo), '.jpg')
                                  or fn:endsWith(fn:toLowerCase(aLogo), '.jpeg')
                                  or fn:endsWith(fn:toLowerCase(aLogo), '.png')
                                  or fn:endsWith(fn:toLowerCase(aLogo), '.gif')
                                  or fn:endsWith(fn:toLowerCase(aLogo), '.webp')}">
															<img src="${ctx}/upload/${aLogo}" alt="어웨이팀 로고"
																style="width: 100%; height: 100%; border-radius: 50%; object-fit: cover;"
																onerror="this.parentElement.textContent='⚽';">
														</c:when>
														<c:otherwise>
															<c:out value="${aLogo}" />
														</c:otherwise>
													</c:choose>
												</c:when>
												<c:otherwise>⚽</c:otherwise>
											</c:choose>
										</div>
									</div>

								</div>
								<%-- /mp-lm-body --%>
								<div class="mp-lm-footer">
									<c:out value="${lm.dateLabel}" />
									·
									<c:out value="${lm.venueLabel}" />
								</div>
							</div>
							<%-- /mp-carousel-slide --%>
						</c:forEach>

					</div>
					<%-- /mp-carousel-track --%>
				</div>
				<%-- /mp-carousel-viewport --%>
			</div>
			<%-- /mp-last-match --%>

			<%-- 통계 카운터 (2분할) --%>
			<div class="mp-stats">
				<div class="mp-stat-card">
					<div class="mp-stat-value js-main-count"
						data-count-target="${empty totalClubCount ? 0 : totalClubCount}">
						0</div>
					<div class="mp-stat-label">등록 팀</div>
				</div>

				<div class="mp-stat-card">
					<div class="mp-stat-value js-main-count"
						data-count-target="${empty totalUserCount ? 0 : totalUserCount}">
						0</div>
					<div class="mp-stat-label">플레이어</div>
				</div>
			</div>

		</div>
	</section>


	<%-- ══════════════════════════════════════════════════════════════
       2. RANKING + SCHEDULE 영역 (좌 30 / 우 70)
       ══════════════════════════════════════════════════════════════ --%>
	<section class="mp-grid">

		<%-- ─ 좌측: TOP 10 RANKING ─ --%>
		<div class="mp-panel mp-ranking" id="mainRankingPanel">
			<div class="mp-panel-head">
				<div class="mp-panel-title">
					<span class="mp-rk-icon">🔥</span> TOP 10 <span
						class="mp-panel-sub">RANKING</span>
				</div>
			</div>

			<%-- 개인/팀 탭 --%>
			<div class="mp-rk-tabs">
				<button type="button"
					class="mp-rk-tab ${MainOption eq 'individual' ? 'on' : ''}"
					onclick="setOption2('individual')">개인</button>
				<button type="button"
					class="mp-rk-tab ${MainOption eq 'team' ? 'on' : ''}"
					onclick="setOption2('team')">팀</button>
			</div>

			<%-- 지표 탭
		개인: 골 / 어시 / MOM / 매너
		팀: 골 / MOM
		--%>
			<div class="mp-rk-stat-tabs">

				<button type="button"
					class="mp-rk-stab ${pOption eq 'goal' ? 'on' : ''}"
					onclick="setOption('goal')">골</button>

				<c:if test="${MainOption eq 'individual'}">
					<button type="button"
						class="mp-rk-stab ${pOption eq 'assist' ? 'on' : ''}"
						onclick="setOption('assist')">어시</button>
				</c:if>

				<button type="button"
					class="mp-rk-stab ${pOption eq 'mom' ? 'on' : ''}"
					onclick="setOption('mom')">MOM</button>

				<c:if test="${MainOption eq 'individual'}">
					<button type="button"
						class="mp-rk-stab ${pOption eq 'manner' ? 'on' : ''}"
						onclick="setOption('manner')">매너</button>
				</c:if>

			</div>

			<%-- 랭킹 리스트 --%>
			<div class="mp-rk-list">

				<%-- 개인 랭킹 리스트 --%>
				<c:if test="${MainOption eq 'individual'}">
					<%-- 골 랭킹 --%>
					<c:if test="${pOption eq 'goal'}">
						<c:forEach var="p" items="${rankingGoal}">
							<a class="mp-rk-item"
								href="${ctx}/user/player/detail.do?userNum=${p.userNum}">

								<div class="mp-rk-rank ${p.rank <= 3 ? 'top' : ''}">
									<c:choose>
										<c:when test="${p.rank == 1}">
											<span class="medal">🥇</span>
										</c:when>
										<c:when test="${p.rank == 2}">
											<span class="medal">🥈</span>
										</c:when>
										<c:when test="${p.rank == 3}">
											<span class="medal">🥉</span>
										</c:when>
										<c:otherwise>${p.rank}</c:otherwise>
									</c:choose>
								</div>

								<div class="mp-rk-info">
									<div class="mp-rk-name">${p.nickName}</div>
									<div class="mp-rk-club">${p.clubName}</div>
								</div>

								<div class="mp-rk-score">${p.totalGoal}</div>
							</a>
						</c:forEach>
					</c:if>


					<%-- 어시 랭킹 --%>
					<c:if test="${pOption eq 'assist'}">
						<c:forEach var="p" items="${rankingAssist}">
							<a class="mp-rk-item"
								href="${ctx}/user/player/detail.do?userNum=${p.userNum}">

								<div class="mp-rk-rank ${p.rank <= 3 ? 'top' : ''}">
									<c:choose>
										<c:when test="${p.rank == 1}">
											<span class="medal">🥇</span>
										</c:when>
										<c:when test="${p.rank == 2}">
											<span class="medal">🥈</span>
										</c:when>
										<c:when test="${p.rank == 3}">
											<span class="medal">🥉</span>
										</c:when>
										<c:otherwise>${p.rank}</c:otherwise>
									</c:choose>
								</div>

								<div class="mp-rk-info">
									<div class="mp-rk-name">${p.nickName}</div>
									<div class="mp-rk-club">${p.clubName}</div>
								</div>

								<div class="mp-rk-score">${p.assist_score}</div>
							</a>
						</c:forEach>
					</c:if>

					<%-- MOM 랭킹 --%>
					<c:if test="${pOption eq 'mom'}">
						<c:forEach var="p" items="${rankingMom}">
							<a class="mp-rk-item"
								href="${ctx}/com/team/detail.do?club_num=${p.clubNum}">

								<div class="mp-rk-rank ${p.rank <= 3 ? 'top' : ''}">
									<c:choose>
										<c:when test="${p.rank == 1}">
											<span class="medal">🥇</span>
										</c:when>
										<c:when test="${p.rank == 2}">
											<span class="medal">🥈</span>
										</c:when>
										<c:when test="${p.rank == 3}">
											<span class="medal">🥉</span>
										</c:when>
										<c:otherwise>${p.rank}</c:otherwise>
									</c:choose>
								</div>

								<div class="mp-rk-info">
									<div class="mp-rk-name">${p.nickName}</div>
									<div class="mp-rk-club">${p.clubName}</div>
								</div>

								<div class="mp-rk-score">${p.mom_score}</div>
							</a>
						</c:forEach>
					</c:if>
					<%-- 매너 랭킹 --%>
					<c:if test="${pOption eq 'manner'}">
						<c:forEach var="p" items="${rankingManner}">
							<a class="mp-rk-item"
								href="${ctx}/user/player/detail.do?userNum=${p.userNum}">

								<div class="mp-rk-rank ${p.rank <= 3 ? 'top' : ''}">
									<c:choose>
										<c:when test="${p.rank == 1}">
											<span class="medal">🥇</span>
										</c:when>
										<c:when test="${p.rank == 2}">
											<span class="medal">🥈</span>
										</c:when>
										<c:when test="${p.rank == 3}">
											<span class="medal">🥉</span>
										</c:when>
										<c:otherwise>${p.rank}</c:otherwise>
									</c:choose>
								</div>

								<div class="mp-rk-info">
									<div class="mp-rk-name">${p.nickName}</div>
									<div class="mp-rk-club">${p.clubName}</div>
								</div>

								<div class="mp-rk-score">${p.manner_score}</div>
							</a>
						</c:forEach>
					</c:if>

				</c:if>
				<%-- 팀 랭킹 리스트 --%>
				<c:if test="${MainOption eq 'team'}">
					<%-- 골 랭킹 --%>
					<c:if test="${pOption eq 'goal'}">
						<c:forEach var="p" items="${rankingGoal}">
							<a class="mp-rk-item"
								href="${ctx}/com/team/detail.do?club_num=${p.clubNum}">

								<div class="mp-rk-rank ${p.rank <= 3 ? 'top' : ''}">
									<c:choose>
										<c:when test="${p.rank == 1}">
											<span class="medal">🥇</span>
										</c:when>
										<c:when test="${p.rank == 2}">
											<span class="medal">🥈</span>
										</c:when>
										<c:when test="${p.rank == 3}">
											<span class="medal">🥉</span>
										</c:when>
										<c:otherwise>${p.rank}</c:otherwise>
									</c:choose>
								</div>

								<div class="mp-rk-info">
									<div class="mp-rk-name">${p.clubName}</div>
									<div class="mp-rk-club">${p.region}</div>
								</div>

								<div class="mp-rk-score">${p.totalGoal}</div>
							</a>
						</c:forEach>
					</c:if>

					<%-- MOM 랭킹 --%>
					<c:if test="${pOption eq 'mom'}">
						<c:forEach var="p" items="${rankingMom}">
							<a class="mp-rk-item"
								href="${ctx}/user/player/detail.do?userNum=${p.userNum}">

								<div class="mp-rk-rank ${p.rank <= 3 ? 'top' : ''}">
									<c:choose>
										<c:when test="${p.rank == 1}">
											<span class="medal">🥇</span>
										</c:when>
										<c:when test="${p.rank == 2}">
											<span class="medal">🥈</span>
										</c:when>
										<c:when test="${p.rank == 3}">
											<span class="medal">🥉</span>
										</c:when>
										<c:otherwise>${p.rank}</c:otherwise>
									</c:choose>
								</div>

								<div class="mp-rk-info">
									<div class="mp-rk-name">${p.clubName}</div>
									<div class="mp-rk-club">${p.region}</div>
								</div>

								<div class="mp-rk-score">${p.mom_score}</div>
							</a>
						</c:forEach>
					</c:if>
				</c:if>






			</div>

			<a class="mp-rk-more" href="${ctx}/com/rank/list.do"> 전체 랭킹 보기 →
			</a>
		</div>


		<%-- ─ 우측: 경기 일정 ─ --%>
		<div class="mp-panel mp-schedule" id="mainSchedulePanel">
			<div class="mp-panel-head">
				<div class="mp-panel-title">경기 일정</div>
			</div>

			<%-- 날짜 탭 --%>
			<div class="mp-sc-date-tabs">
				<c:forEach var="d" items="${dateTabs}">
					<button type="button"
						class="mp-sc-dtab ${d eq activeDate ? 'on' : ''}"
						onclick="setDate('${d}')">

						<c:out value="${d}" />
					</button>
				</c:forEach>
			</div>

			<%-- 시간대별 매치 --%>
			<c:choose>
				<c:when test="${empty scheduleByTime}">
					<div class="mp-empty">
						<div class="mp-empty-icon">⚽</div>
						<div class="mp-empty-msg">예정된 경기가 없습니다</div>
					</div>
				</c:when>
				<c:otherwise>
					<div class="mp-sc-list">
						<c:forEach var="entry" items="${scheduleByTime}">
							<div class="mp-sc-time-group">
								<div class="mp-sc-time">
									<c:out value="${fn:substring(entry,0,2)}" />
									:00~
									<c:out value="${fn:substring(entry,2,4)}" />
									:00
								</div>
								<div class="mp-sc-matches">
									<c:forEach var="m" items="${entry.value}">

									    <c:choose>
									        <%-- 비로그인: 상세로 바로 보내지 않고 로그인 페이지로 이동 --%>
									        <c:when test="${empty sessionScope.loginUser}">
									            <c:set var="scheduleMatchHref"
									                   value="${ctx}/users/loginUserForm.do" />
									            <c:set var="scheduleMatchClass"
									                   value="mp-sc-match js-login-required" />
									            <c:set var="scheduleMatchMessage"
									                   value="로그인 후 경기 상세정보를 확인할 수 있습니다." />
									        </c:when>
									
									        <%-- 로그인: 경기 상세 이동 --%>
									        <c:otherwise>
									            <c:set var="scheduleMatchHref"
									                   value="${ctx}/com/match/detail.do?match_num=${m.match_num}" />
									            <c:set var="scheduleMatchClass"
									                   value="mp-sc-match" />
									            <c:set var="scheduleMatchMessage"
									                   value="" />
									        </c:otherwise>
									    </c:choose>
									
									    <a class="${scheduleMatchClass}"
									       href="${scheduleMatchHref}"
									       data-message="${scheduleMatchMessage}">
											<span class="mp-sc-level tier-${m.tierClass}"> <span
												class="mp-sc-tier-prefix">티어</span> <c:out
													value="${m.tierLabel}" />
										</span>
											<div class="mp-sc-team home">
												<span class="mp-sc-logo"> <c:choose>
														<c:when test="${not empty m.home_photo}">
															<c:set var="mainHomePhoto" value="${m.home_photo}" />

															<c:choose>
																<%-- 외부 URL --%>
																<c:when
																	test="${fn:startsWith(mainHomePhoto, 'http://') or fn:startsWith(mainHomePhoto, 'https://')}">
																	<img src="${mainHomePhoto}" alt="홈팀 로고"
																		style="width: 100%; height: 100%; border-radius: 50%; object-fit: cover;"
																		onerror="this.remove();this.parentElement.textContent='H';">
																</c:when>

																<%-- /upload/a.png, /uploads/club/a.png --%>
																<c:when test="${fn:startsWith(mainHomePhoto, '/')}">
																	<img src="${ctx}${mainHomePhoto}" alt="홈팀 로고"
																		style="width: 100%; height: 100%; border-radius: 50%; object-fit: cover;"
																		onerror="this.remove();this.parentElement.textContent='H';">
																</c:when>

																<%-- upload/a.png, uploads/club/a.png --%>
																<c:when
																	test="${fn:startsWith(mainHomePhoto, 'upload/') or fn:startsWith(mainHomePhoto, 'uploads/')}">
																	<img src="${ctx}/${mainHomePhoto}" alt="홈팀 로고"
																		style="width: 100%; height: 100%; border-radius: 50%; object-fit: cover;"
																		onerror="this.remove();this.parentElement.textContent='H';">
																</c:when>

																<%-- 파일명만 있는 경우 --%>
																<c:otherwise>
																	<img src="${ctx}/upload/${mainHomePhoto}" alt="홈팀 로고"
																		style="width: 100%; height: 100%; border-radius: 50%; object-fit: cover;"
																		onerror="this.remove();this.parentElement.textContent='H';">
																</c:otherwise>
															</c:choose>
														</c:when>

														<c:otherwise>H</c:otherwise>
													</c:choose>
												</span> <span class="mp-sc-tn"><c:out value="${m.home_name}" /></span>
											</div>
											<div class="mp-sc-vs">VS</div>
											<div class="mp-sc-team away">
												<span class="mp-sc-logo"> <c:choose>
														<c:when test="${not empty m.away_photo}">
															<c:set var="mainAwayPhoto" value="${m.away_photo}" />

															<c:choose>
																<%-- 외부 URL --%>
																<c:when
																	test="${fn:startsWith(mainAwayPhoto, 'http://') or fn:startsWith(mainAwayPhoto, 'https://')}">
																	<img src="${mainAwayPhoto}" alt="어웨이팀 로고"
																		style="width: 100%; height: 100%; border-radius: 50%; object-fit: cover;"
																		onerror="this.remove();this.parentElement.textContent='A';">
																</c:when>

																<%-- /upload/a.png, /uploads/club/a.png --%>
																<c:when test="${fn:startsWith(mainAwayPhoto, '/')}">
																	<img src="${ctx}${mainAwayPhoto}" alt="어웨이팀 로고"
																		style="width: 100%; height: 100%; border-radius: 50%; object-fit: cover;"
																		onerror="this.remove();this.parentElement.textContent='A';">
																</c:when>

																<%-- upload/a.png, uploads/club/a.png --%>
																<c:when
																	test="${fn:startsWith(mainAwayPhoto, 'upload/') or fn:startsWith(mainAwayPhoto, 'uploads/')}">
																	<img src="${ctx}/${mainAwayPhoto}" alt="어웨이팀 로고"
																		style="width: 100%; height: 100%; border-radius: 50%; object-fit: cover;"
																		onerror="this.remove();this.parentElement.textContent='A';">
																</c:when>

																<%-- 파일명만 있는 경우 --%>
																<c:otherwise>
																	<img src="${ctx}/upload/${mainAwayPhoto}" alt="어웨이팀 로고"
																		style="width: 100%; height: 100%; border-radius: 50%; object-fit: cover;"
																		onerror="this.remove();this.parentElement.textContent='A';">
																</c:otherwise>
															</c:choose>
														</c:when>

														<c:otherwise>A</c:otherwise>
													</c:choose>
												</span> <span class="mp-sc-tn"><c:out value="${m.away_name}" /></span>
											</div>
											<div class="mp-sc-score">
												${m.home_score}:${m.away_score}</div>
											<div class="mp-sc-status ${m.mainStatusClass}">
												<c:out value="${m.mainStatusLabel}" />
											</div>
										</a>
									</c:forEach>
								</div>
							</div>
						</c:forEach>
					</div>
				</c:otherwise>
			</c:choose>

			<a class="mp-sc-more" href="${ctx}/com/match/list.do"> 전체 경기 보기 →
			</a>
		</div>

	</section>

</div>
<script>
/* =========================================================
   TOP 10 RANKING 탭 AJAX 전환
   - 개인/팀/골/어시/MOM 클릭 시 전체 페이지 새로고침 X
   - 현재 스크롤 위치 유지
   - 서버에서 갱신된 main.jsp를 받아 랭킹 패널만 교체
========================================================= */

var mainRankingRequestSeq = 0;

function setOption(option){
    changeMainRanking('option', option);
}

function setOption2(moption){
    /*
      팀 랭킹은 골/MOM만 사용한다.
      현재 개인 어시 또는 개인 매너 상태에서 팀을 누르면 팀 골로 이동한다.
    */
    if (moption === 'team') {
        var params = new URLSearchParams(window.location.search);
        var currentOption = params.get('option') || '${pOption}';

        if (currentOption === 'assist' || currentOption === 'manner') {
            changeMainRankingPair('team', 'goal');
            return;
        }
    }

    changeMainRanking('moption', moption);
}

function changeMainRanking(paramName, paramValue){
    var rankingPanel = document.getElementById('mainRankingPanel');

    /*
      혹시 fetch나 DOMParser를 지원하지 않는 브라우저면
      기존 방식으로 이동하되 스크롤만 복원한다.
    */
    if(!rankingPanel || !window.fetch || !window.DOMParser){
        moveMainWithScroll(paramName, paramValue);
        return;
    }

    var keepScrollY = window.scrollY || window.pageYOffset || 0;

    var params = new URLSearchParams(window.location.search);
    params.set(paramName, paramValue);

    /*
      현재 선택 상태 유지용
      예: 골 선택 중 팀 버튼을 누르면 팀 + 골 상태 유지
    */
    if(!params.get('option')){
        params.set('option', '${pOption}');
    }

    if(!params.get('moption')){
        params.set('moption', '${MainOption}');
    }

    var requestUrl = '${ctx}/main/main.do?' + params.toString();

    /*
      빠르게 여러 번 클릭했을 때
      마지막 요청 결과만 반영하기 위한 번호
    */
    var currentSeq = ++mainRankingRequestSeq;

    rankingPanel.classList.add('is-loading');
    rankingPanel.classList.add('is-switching');

    fetch(requestUrl, {
        method: 'GET',
        headers: {
            'X-Requested-With': 'XMLHttpRequest'
        }
    })
    .then(function(response){
        if(!response.ok){
            throw new Error('ranking request failed: ' + response.status);
        }

        return response.text();
    })
    .then(function(html){
        /*
          여러 버튼을 빠르게 누른 경우,
          이전 요청 결과는 무시
        */
        if(currentSeq !== mainRankingRequestSeq){
            return;
        }

        var doc = new DOMParser().parseFromString(html, 'text/html');
        var nextRankingPanel = doc.getElementById('mainRankingPanel');

        if(!nextRankingPanel){
            throw new Error('mainRankingPanel not found');
        }

        /*
          핵심:
          페이지 전체 교체 X
          TOP 10 RANKING 내부만 교체
        */
        rankingPanel.innerHTML = nextRankingPanel.innerHTML;

        /*
          주소창의 option/moption 값은 조용히 변경
          페이지 새로고침은 하지 않음
        */
        window.history.replaceState(null, '', requestUrl);

        /*
          혹시 브라우저가 위치를 흔들어도
          클릭 전 위치로 다시 고정
        */
        window.scrollTo(0, keepScrollY);
    })
    .catch(function(){
        /*
          AJAX 실패 시 안전하게 기존 페이지 이동 방식 사용
          대신 스크롤 위치는 복원
        */
        sessionStorage.setItem('mainScrollY', String(keepScrollY));
        window.location.href = requestUrl;
    })
    .finally(function(){
        if(currentSeq === mainRankingRequestSeq){
            rankingPanel.classList.remove('is-loading');

            setTimeout(function(){
                rankingPanel.classList.remove('is-switching');
            }, 260);
        }
    });
}

function changeMainRankingPair(moption, option){
    var rankingPanel = document.getElementById('mainRankingPanel');

    if(!rankingPanel || !window.fetch || !window.DOMParser){
        moveMainPairWithScroll(moption, option);
        return;
    }

    var keepScrollY = window.scrollY || window.pageYOffset || 0;

    var params = new URLSearchParams(window.location.search);
    params.set('moption', moption);
    params.set('option', option);

    if(!params.get('date')){
        params.set('date', '${activeDate}');
    }

    var requestUrl = '${ctx}/main/main.do?' + params.toString();
    var currentSeq = ++mainRankingRequestSeq;

    rankingPanel.classList.add('is-loading');
    rankingPanel.classList.add('is-switching');

    fetch(requestUrl, {
        method: 'GET',
        headers: {
            'X-Requested-With': 'XMLHttpRequest'
        }
    })
    .then(function(response){
        if(!response.ok){
            throw new Error('ranking request failed: ' + response.status);
        }

        return response.text();
    })
    .then(function(html){
        if(currentSeq !== mainRankingRequestSeq){
            return;
        }

        var doc = new DOMParser().parseFromString(html, 'text/html');
        var nextRankingPanel = doc.getElementById('mainRankingPanel');

        if(!nextRankingPanel){
            throw new Error('mainRankingPanel not found');
        }

        rankingPanel.innerHTML = nextRankingPanel.innerHTML;
        window.history.replaceState(null, '', requestUrl);
        window.scrollTo(0, keepScrollY);
    })
    .catch(function(){
        sessionStorage.setItem('mainScrollY', String(keepScrollY));
        window.location.href = requestUrl;
    })
    .finally(function(){
        if(currentSeq === mainRankingRequestSeq){
            rankingPanel.classList.remove('is-loading');

            setTimeout(function(){
                rankingPanel.classList.remove('is-switching');
            }, 260);
        }
    });
}

function moveMainPairWithScroll(moption, option){
    sessionStorage.setItem(
        'mainScrollY',
        String(window.scrollY || window.pageYOffset || 0)
    );

    var params = new URLSearchParams(window.location.search);
    params.set('moption', moption);
    params.set('option', option);

    window.location.href = '${ctx}/main/main.do?' + params.toString();
}

function moveMainWithScroll(paramName, paramValue){
    sessionStorage.setItem(
        'mainScrollY',
        String(window.scrollY || window.pageYOffset || 0)
    );

    var params = new URLSearchParams(window.location.search);
    params.set(paramName, paramValue);

    window.location.href = '${ctx}/main/main.do?' + params.toString();
}

/* =========================================================
경기 일정 날짜 탭 AJAX 전환
- 날짜 클릭 시 전체 페이지 새로고침 X
- 현재 스크롤 위치 유지
- 경기 일정 패널만 교체
========================================================= */

var mainScheduleRequestSeq = 0;

function setDate(date){
 changeMainSchedule(date);
}

function changeMainSchedule(date){
 var schedulePanel = document.getElementById('mainSchedulePanel');

 /*
   fetch / DOMParser 미지원이면 기존 이동 방식 사용
   대신 스크롤 위치는 복원
 */
 if(!schedulePanel || !window.fetch || !window.DOMParser){
     moveMainDateWithScroll(date);
     return;
 }

 var keepScrollY = window.scrollY || window.pageYOffset || 0;

 var params = new URLSearchParams(window.location.search);
 params.set('date', date);

 /*
   랭킹 선택값도 유지
   날짜 누를 때 개인/팀, 골/어시/MOM 선택이 초기화되지 않게 함
 */
 if(!params.get('option')){
     params.set('option', '${pOption}');
 }

 if(!params.get('moption')){
     params.set('moption', '${MainOption}');
 }

 var requestUrl = '${ctx}/main/main.do?' + params.toString();

 /*
   날짜를 빠르게 여러 번 눌렀을 때
   마지막 요청 결과만 화면에 반영
 */
 var currentSeq = ++mainScheduleRequestSeq;

 schedulePanel.classList.add('is-loading');

 fetch(requestUrl, {
     method: 'GET',
     headers: {
         'X-Requested-With': 'XMLHttpRequest'
     }
 })
 .then(function(response){
     if(!response.ok){
         throw new Error('schedule request failed: ' + response.status);
     }

     return response.text();
 })
 .then(function(html){
     if(currentSeq !== mainScheduleRequestSeq){
         return;
     }

     var doc = new DOMParser().parseFromString(html, 'text/html');
     var nextSchedulePanel = doc.getElementById('mainSchedulePanel');

     if(!nextSchedulePanel){
         throw new Error('mainSchedulePanel not found');
     }

     /*
       핵심:
       페이지 전체 교체 X
       경기 일정 패널 내부만 교체
     */
     schedulePanel.innerHTML = nextSchedulePanel.innerHTML;

     /*
       주소창 date 값만 조용히 변경
       새로고침은 하지 않음
     */
     window.history.replaceState(null, '', requestUrl);

     /*
       혹시 위치가 흔들려도 클릭 전 위치로 고정
     */
     window.scrollTo(0, keepScrollY);
 })
 .catch(function(){
     /*
       AJAX 실패 시 기존 방식으로 이동
       그래도 스크롤은 복원
     */
     sessionStorage.setItem('mainScrollY', String(keepScrollY));
     window.location.href = requestUrl;
 })
 .finally(function(){
     if(currentSeq === mainScheduleRequestSeq){
         schedulePanel.classList.remove('is-loading');
     }
 });
}

function moveMainDateWithScroll(date){
 sessionStorage.setItem(
     'mainScrollY',
     String(window.scrollY || window.pageYOffset || 0)
 );

 var params = new URLSearchParams(window.location.search);
 params.set('date', date);

 window.location.href = '${ctx}/main/main.do?' + params.toString();
}

/*
  setDate 또는 AJAX 실패 fallback으로 페이지 이동한 경우
  이전 스크롤 위치 복원
*/
window.addEventListener('load', function(){
    var scrollY = sessionStorage.getItem('mainScrollY');

    if(scrollY !== null){
        window.scrollTo({
            top: parseInt(scrollY, 10),
            behavior: 'auto'
        });

        sessionStorage.removeItem('mainScrollY');
    }
});
</script>
<script>
/* =========================================================
   TOP 10 RANKING 자동 순환 효과
   순서:
   개인 골 → 개인 어시 → 개인 MOM → 개인 매너 → 팀 골 → 팀 MOM
========================================================= */
(function () {
    var rankingAutoTimer = null;
    var rankingAutoIndex = 0;
    var intervalMs = 4200;

    var sequence = [
        { moption: 'individual', option: 'goal' },
        { moption: 'individual', option: 'assist' },
        { moption: 'individual', option: 'mom' },
        { moption: 'individual', option: 'manner' },
        { moption: 'team',       option: 'goal' },
        { moption: 'team',       option: 'mom' }
    ];

    function getCurrentKey() {
        var params = new URLSearchParams(window.location.search);
        var moption = params.get('moption') || '${MainOption}';
        var option = params.get('option') || '${pOption}';

        return moption + ':' + option;
    }

    function syncIndexToCurrent() {
        var currentKey = getCurrentKey();

        for (var i = 0; i < sequence.length; i++) {
            if ((sequence[i].moption + ':' + sequence[i].option) === currentKey) {
                rankingAutoIndex = i;
                return;
            }
        }

        rankingAutoIndex = 0;
    }

    function rotateRanking() {
        var panel = document.getElementById('mainRankingPanel');

        if (!panel) {
            return;
        }

        /*
          사용자가 랭킹 영역에 마우스를 올려 보고 있을 때는 자동 전환을 잠깐 멈춘다.
          읽는 도중 갑자기 바뀌는 느낌을 줄이기 위함.
        */
        if (panel.matches(':hover')) {
            return;
        }

        rankingAutoIndex = (rankingAutoIndex + 1) % sequence.length;

        var next = sequence[rankingAutoIndex];

        if (typeof changeMainRankingPair === 'function') {
            changeMainRankingPair(next.moption, next.option);
        }
    }

    function startRankingAutoRotate() {
        syncIndexToCurrent();

        if (rankingAutoTimer) {
            clearInterval(rankingAutoTimer);
        }

        rankingAutoTimer = setInterval(rotateRanking, intervalMs);
    }

    document.addEventListener('DOMContentLoaded', startRankingAutoRotate);
})();
</script>

<script>
/* ── 지난 매치 캐러셀 ── */
(function () {
  var track     = document.getElementById('carouselTrack');
  var indicator = document.getElementById('carouselIndicator');
  var prevBtn   = document.getElementById('carouselPrev');
  var nextBtn   = document.getElementById('carouselNext');
  if (!track) return;

  var slides  = track.querySelectorAll('.mp-carousel-slide');
  var total   = slides.length;
  var current = 0;
  var autoTimer;

  function goTo(idx) {
    current = (idx + total) % total;
    track.style.transform = 'translateX(-' + (current * 100) + '%)';
    indicator.textContent = (current + 1) + ' / ' + total;
  }

  function startAuto() {
    autoTimer = setInterval(function () { goTo(current + 1); }, 4000);
  }
  function stopAuto() { clearInterval(autoTimer); }

  prevBtn.addEventListener('click', function () { stopAuto(); goTo(current - 1); startAuto(); });
  nextBtn.addEventListener('click', function () { stopAuto(); goTo(current + 1); startAuto(); });

  // 터치 스와이프
  var startX = 0;
  track.addEventListener('touchstart', function (e) { startX = e.touches[0].clientX; }, { passive: true });
  track.addEventListener('touchend', function (e) {
    var diff = startX - e.changedTouches[0].clientX;
    if (Math.abs(diff) > 40) { stopAuto(); goTo(current + (diff > 0 ? 1 : -1)); startAuto(); }
  }, { passive: true });

  goTo(0);
  startAuto();
})();

</script>
<script src="${ctx}/js/soccer-ball.js"></script>
<script>
/* =========================================================
   TOP 10 RANKING + 경기 일정 스크롤 등장 효과
========================================================= */
(function () {
  var grid = document.querySelector('.mp-grid');

  if (!grid) return;

  /*
    JS가 실행된 경우에만 reveal-ready를 붙인다.
    그래서 JS가 꺼져도 콘텐츠가 안 보이는 문제는 없음.
  */
  grid.classList.add('reveal-ready');

  /*
    구형 브라우저 대응:
    IntersectionObserver가 없으면 그냥 바로 보이게 처리
  */
  if (!('IntersectionObserver' in window)) {
    grid.classList.add('is-visible');
    return;
  }

  var observer = new IntersectionObserver(function (entries, obs) {
    entries.forEach(function (entry) {
      if (entry.isIntersecting) {
        grid.classList.add('is-visible');

        /*
          한 번만 나타나게 한다.
          다시 위로 올렸다 내려도 반복 안 됨.
        */
        obs.unobserve(entry.target);
      }
    });
  }, {
    threshold: 0.18,
    rootMargin: '0px 0px -80px 0px'
  });

  observer.observe(grid);
})();
</script>
<script>
/* =========================================================
   메인 화면 통계 카운트업
   - 등록 팀 / 플레이어
   - 0부터 실제 숫자까지 부드럽게 증가
========================================================= */
(function () {
  function easeOutCubic(t) {
    return 1 - Math.pow(1 - t, 3);
  }

  function animateCount(counter) {
    var rawTarget = counter.getAttribute('data-count-target') || '0';
    var target = parseInt(String(rawTarget).replace(/,/g, ''), 10);

    if (isNaN(target)) {
      target = 0;
    }

    var duration = 1200;
    var startTime = null;

    counter.textContent = '0';

    function frame(now) {
      if (!startTime) {
        startTime = now;
      }

      var progress = Math.min((now - startTime) / duration, 1);
      var eased = easeOutCubic(progress);
      var value = Math.round(target * eased);

      counter.textContent = value.toLocaleString('ko-KR');

      if (progress < 1) {
        requestAnimationFrame(frame);
      } else {
        counter.textContent = target.toLocaleString('ko-KR');
      }
    }

    requestAnimationFrame(frame);
  }

  function initMainCounters() {
    var counters = document.querySelectorAll('.js-main-count[data-count-target]');

    if (!counters.length) {
      return;
    }

    /*
      통계 영역이 화면에 보이는 순간 애니메이션 시작.
      메인 hero 영역이라 보통 페이지 진입 직후 바로 실행됨.
    */
    if ('IntersectionObserver' in window) {
      var observer = new IntersectionObserver(function (entries, obs) {
        entries.forEach(function (entry) {
          if (entry.isIntersecting) {
            var counter = entry.target;

            if (counter.dataset.animated === 'true') {
              return;
            }

            counter.dataset.animated = 'true';
            animateCount(counter);
            obs.unobserve(counter);
          }
        });
      }, {
        threshold: 0.4
      });

      counters.forEach(function (counter) {
        observer.observe(counter);
      });

      return;
    }

    /*
      IntersectionObserver 미지원 브라우저 대응
    */
    counters.forEach(function (counter) {
      if (counter.dataset.animated === 'true') {
        return;
      }

      counter.dataset.animated = 'true';
      animateCount(counter);
    });
  }

  document.addEventListener('DOMContentLoaded', initMainCounters);
})();
</script>
<script>
document.addEventListener('click', function(event) {
    const loginRequiredLink = event.target.closest('.js-login-required');

    if (!loginRequiredLink) {
        return;
    }

    event.preventDefault();

    const message = loginRequiredLink.dataset.message || '로그인 후 이용 가능합니다.';
    const loginUrl = loginRequiredLink.getAttribute('href');

    alert(message);
    location.href = loginUrl;
});
</script>
<%@ include file="/WEB-INF/views/common/footer.jsp"%>