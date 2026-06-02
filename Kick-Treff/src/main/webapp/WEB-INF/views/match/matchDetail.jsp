<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>

<c:set var="pageTitle" value="매치 상세" />
<c:set var="activeNav" value="match" />
<c:set var="pageCss" value="match-detail.css" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="md-page">

  <div class="md-top">
    <a href="${ctx}/com/match/list.do" class="md-back">
	  <span>←</span>
	  매치 목록으로
	</a>
  </div>

  <section class="md-hero">

    <div class="md-hero-left">
      <div class="md-eyebrow">
        <c:choose>
          <c:when test="${detail.s_type == 1}">⚽ FOOTBALL MATCH</c:when>
          <c:when test="${detail.s_type == 2}">🥅 FUTSAL MATCH</c:when>
        </c:choose>
      </div>

      <h1 class="md-title">
        <c:out value="${detail.match_title}" />
      </h1>

      <div class="md-badges">
        <c:choose>
          <c:when test="${detail.status == 1}">
            <span class="md-badge status-recruiting">모집중</span>
          </c:when>
          <c:when test="${detail.status == 2}">
            <span class="md-badge status-confirmed">확정</span>
          </c:when>
          <c:when test="${detail.status == 3}">
            <span class="md-badge status-done">종료</span>
          </c:when>
          <c:otherwise>
            <span class="md-badge status-cancelled">취소</span>
          </c:otherwise>
        </c:choose>

        <c:choose>
          <c:when test="${detail.tier == 1}">
            <span class="md-badge tier-bronze">Bronze</span>
          </c:when>
          <c:when test="${detail.tier == 2}">
            <span class="md-badge tier-silver">Silver</span>
          </c:when>
          <c:when test="${detail.tier == 3}">
            <span class="md-badge tier-gold">Gold</span>
          </c:when>
          <c:when test="${detail.tier == 4}">
            <span class="md-badge tier-platinum">Platinum</span>
          </c:when>
          <c:when test="${detail.tier == 5}">
            <span class="md-badge tier-diamond">Diamond</span>
          </c:when>
        </c:choose>
      </div>

      <div class="md-meta-grid">
        <div class="md-meta-card">
          <span class="md-meta-label">날짜</span>
          <strong>
            <fmt:formatDate value="${detail.res_date}" pattern="yyyy.MM.dd" />
          </strong>
        </div>

        <div class="md-meta-card">
          <span class="md-meta-label">시간</span>
          <strong>
            <c:out value="${fn:substring(detail.res_time,0,2)}"/>:00~
            <c:out value="${fn:substring(detail.res_time,2,4)}" />:00
          </strong>
        </div>

        <div class="md-meta-card">
          <span class="md-meta-label">모집 인원</span>
          <strong>${detail.pnum}명</strong>
        </div>

        <div class="md-meta-card">
          <span class="md-meta-label">개설자</span>
          <strong><c:out value="${detail.host_nickname}" /></strong>
        </div>

        <%-- 경기 완료 후 기록 요약 --%>
        <c:if test="${detail.status == 3}">
          <c:choose>
            <c:when test="${not hasPlayerRecord}">
              <div class="md-meta-card md-record-meta full processing">
				  <div class="md-record-line-left">
				    <span class="md-meta-label">기록 상태</span>
				    <strong>기입 중입니다</strong>
				  </div>
				</div>
            </c:when>

            <c:otherwise>
             <div class="md-meta-card md-record-meta full mom">
			  <div class="md-record-line-left">
			    <span class="md-meta-label">MOM</span>
			    <strong>
			      <c:choose>
			        <c:when test="${momVoteCount > 0}">
			          <c:out value="${momName}" />
			        </c:when>
			        <c:otherwise>
			          선정 전
			        </c:otherwise>
			      </c:choose>
			    </strong>
			  </div>
			
			  <em>${momVoteCount}표</em>
			</div>
				
				<div class="md-meta-card md-record-meta full goal">
				  <div class="md-record-line-left">
				    <span class="md-meta-label">득점왕</span>
				    <strong>
				      <c:choose>
				        <c:when test="${maxGoal > 0}">
				          <c:out value="${goalKingName}" />
				        </c:when>
				        <c:otherwise>
				          없음
				        </c:otherwise>
				      </c:choose>
				    </strong>
				  </div>
				
				  <em>${maxGoal}골</em>
				</div>
				
				<div class="md-meta-card md-record-meta full assist">
				  <div class="md-record-line-left">
				    <span class="md-meta-label">도움왕</span>
				    <strong>
				      <c:choose>
				        <c:when test="${maxAssist > 0}">
				          <c:out value="${assistKingName}" />
				        </c:when>
				        <c:otherwise>
				          없음
				        </c:otherwise>
				      </c:choose>
				    </strong>
				  </div>
				
				  <em>${maxAssist}도움</em>
				</div>
            </c:otherwise>
          </c:choose>
        </c:if>
      </div>
    </div>

    <div class="md-score-card md-status-${detail.status}">
      <div class="md-score-label">MATCH UP</div>

      <div class="md-teams">

        <%-- 홈팀 --%>
        <div class="md-team">
          <div class="md-logo">
            <c:choose>
              <c:when test="${not empty detail.home_photo}">
                <c:choose>
                  <c:when test="${fn:startsWith(detail.home_photo, 'http://') or fn:startsWith(detail.home_photo, 'https://')}">
                    <c:set var="detailHomePhotoSrc" value="${detail.home_photo}" />
                  </c:when>
                  <c:when test="${fn:startsWith(detail.home_photo, '/')}">
                    <c:set var="detailHomePhotoSrc" value="${ctx}${detail.home_photo}" />
                  </c:when>
                  <c:when test="${fn:startsWith(detail.home_photo, 'upload/') or fn:startsWith(detail.home_photo, 'uploads/')}">
                    <c:set var="detailHomePhotoSrc" value="${ctx}/${detail.home_photo}" />
                  </c:when>
                  <c:otherwise>
                    <c:set var="detailHomePhotoSrc" value="${ctx}/upload/${detail.home_photo}" />
                  </c:otherwise>
                </c:choose>
                <img src="${detailHomePhotoSrc}" alt="홈팀 로고"
                     onerror="this.remove();this.parentElement.innerHTML='<span>H</span>';">
              </c:when>
              <c:otherwise>
                <span>H</span>
              </c:otherwise>
            </c:choose>
          </div>

          <div class="md-team-name">
            <c:out value="${detail.home_name}" />
          </div>
        </div>

        <%-- MATCH UP 상단은 항상 VS만 표시 --%>
		<div class="md-vs-box">
		  <div class="md-vs">VS</div>
		</div>

        <%-- 어웨이팀 --%>
        <div class="md-team">
          <div class="md-logo ${empty detail.away_name ? 'empty' : ''}">
            <c:choose>
              <c:when test="${not empty detail.away_photo}">
                <c:choose>
                  <c:when test="${fn:startsWith(detail.away_photo, 'http://') or fn:startsWith(detail.away_photo, 'https://')}">
                    <c:set var="detailAwayPhotoSrc" value="${detail.away_photo}" />
                  </c:when>
                  <c:when test="${fn:startsWith(detail.away_photo, '/')}">
                    <c:set var="detailAwayPhotoSrc" value="${ctx}${detail.away_photo}" />
                  </c:when>
                  <c:when test="${fn:startsWith(detail.away_photo, 'upload/') or fn:startsWith(detail.away_photo, 'uploads/')}">
                    <c:set var="detailAwayPhotoSrc" value="${ctx}/${detail.away_photo}" />
                  </c:when>
                  <c:otherwise>
                    <c:set var="detailAwayPhotoSrc" value="${ctx}/upload/${detail.away_photo}" />
                  </c:otherwise>
                </c:choose>
                <img src="${detailAwayPhotoSrc}" alt="어웨이팀 로고"
                     onerror="this.remove();this.parentElement.innerHTML='<span>A</span>';">
              </c:when>
              <c:otherwise>
                <span>A</span>
              </c:otherwise>
            </c:choose>
          </div>

          <div class="md-team-name ${empty detail.away_name ? 'empty' : ''}">
            <c:choose>
              <c:when test="${empty detail.away_name}">
                상대팀 모집중
              </c:when>
              <c:otherwise>
                <c:out value="${detail.away_name}" />
              </c:otherwise>
            </c:choose>
          </div>
        </div>

      </div>

      <%-- 경기 종료일 때만 결과 박스 출력 --%>
      <c:if test="${detail.status == 3}">
        <div class="md-result-box">
          <div class="md-result-title">경기 결과</div>

          <div class="md-result-score-row">
            <div class="md-result-team">
              <span class="team-name">
                <c:out value="${detail.home_name}" />
              </span>
              <strong>${detail.home_score}</strong>
            </div>

            <div class="md-result-vs">:</div>

            <div class="md-result-team">
              <span class="team-name">
                <c:choose>
                  <c:when test="${empty detail.away_name}">
                    상대팀
                  </c:when>
                  <c:otherwise>
                    <c:out value="${detail.away_name}" />
                  </c:otherwise>
                </c:choose>
              </span>
              <strong>${detail.away_score}</strong>
            </div>
          </div>

          <c:choose>
            <c:when test="${not empty detail.win_name}">
              <div class="md-winner">
                🏆 승리팀 <strong><c:out value="${detail.win_name}" /></strong>
              </div>
            </c:when>
            <c:otherwise>
              <div class="md-draw">
                🤝 무승부
              </div>
            </c:otherwise>
          </c:choose>
        </div>
      </c:if>

      <div class="md-actions">
        <c:choose>

          <%-- 모집중 + 상대팀 없음 + 팀장 + 내 팀이 홈팀이 아닐 때 신청 가능 --%>
          <c:when test="${detail.status == 1 
                         and empty detail.away_name 
                         and role == 2 
                         and detail.home_num != club_num
                         and not hasApplied
                         and canApplyByTier}">
            <form method="post" action="${ctx}/com/match/application/insert.do">
              <input type="hidden" name="match_num" value="${detail.match_num}">
              <button type="submit" class="md-btn primary">
                매치 신청하기
              </button>
            </form>
          </c:when>
          
          <c:when test="${detail.status == 1 
               and empty detail.away_name 
               and role == 2 
               and detail.home_num != club_num
               and not hasApplied
               and not canApplyByTier}">
			  <button type="button" class="md-btn disabled">
			    티어 제한으로 신청 불가
			  </button>
			</c:when>

          <%-- 이미 신청한 경우 --%>
          <c:when test="${hasApplied}">
            <button type="button" class="md-btn disabled">
              이미 신청한 매치
            </button>
          </c:when>

          <%-- 내가 만든 매치인 경우 --%>
          <c:when test="${detail.home_num == club_num}">
            <button type="button" class="md-btn disabled">
              내 팀 매치
            </button>
          </c:when>

          <%-- 팀장이 아닌 경우 --%>
          <c:when test="${role != 2}">
            <button type="button" class="md-btn disabled">
              팀장만 신청 가능
            </button>
          </c:when>

          <%-- 그 외: 확정/종료/취소 등 --%>
          <c:otherwise>
            <button type="button" class="md-btn disabled">
              신청 불가
            </button>
          </c:otherwise>

        </c:choose>

      </div>

    </div>

  </section>

  <section class="md-content">

    <div class="md-main-col">

      <div class="md-panel">
        <div class="md-panel-head">
          <h2>구장 정보</h2>
          <span>STADIUM</span>
        </div>

        <div class="md-info-list">
          <div class="md-info-row">
            <span>구장명</span>
            <strong><c:out value="${detail.stadium_name}" /></strong>
          </div>

          <div class="md-info-row">
            <span>주소</span>
            <strong><c:out value="${detail.address}" /></strong>
          </div>

          <div class="md-info-row">
            <span>연락처</span>
            <strong><c:out value="${detail.stadium_phone}" /></strong>
          </div>

          <div class="md-info-row">
            <span>대관료</span>
            <strong>
              <fmt:formatNumber value="${detail.stadium_fee}" pattern="#,###" />원
            </strong>
          </div>

          <div class="md-info-row">
            <span>종목</span>
            <strong>
              <c:choose>
                <c:when test="${detail.s_type == 1}">축구</c:when>
                <c:when test="${detail.s_type == 2}">풋살</c:when>
              </c:choose>
            </strong>
          </div>
        </div>
      </div>

      <%-- 경기 기록 / 선수 개인 기록 --%>
      <c:if test="${detail.status == 2 and matchTimePassed}">
        <div class="md-panel">
          <div class="md-panel-head">
            <h2>경기 기록</h2>
            <span>RECORD</span>
          </div>

          <div class="md-record-wait">
            <strong>아직 기입 중입니다.</strong>
            <p>경기 시간이 지났으며, 심판이 경기 결과와 선수 기록을 입력하는 중입니다.</p>
          </div>
        </div>
      </c:if>

      <c:if test="${detail.status == 3}">
        <div class="md-panel">
          <div class="md-panel-head">
            <h2>선수 개인 기록</h2>
            <span>PLAYER RECORD</span>
          </div>

          <c:choose>
            <c:when test="${empty playerRecordList}">
              <div class="md-record-wait">
                <strong>선수 기록 기입 중입니다.</strong>
                <p>경기 결과는 등록되었지만 선수 개인 기록은 아직 입력되지 않았습니다.</p>
              </div>
            </c:when>

            <c:otherwise>
              <div class="md-record-summary">

                <%-- 득점자 --%>
                <div class="md-record-group">
                  <div class="md-record-group-title">득점</div>

                  <c:set var="hasGoal" value="false" />

                  <div class="md-record-list">
                    <c:forEach var="r" items="${playerRecordList}">
                      <c:if test="${r.goal > 0}">
                        <c:set var="hasGoal" value="true" />
                        <div class="md-record-item">
                          <div>
                            <strong><c:out value="${r.name}" /></strong>
                            <span><c:out value="${r.club_name}" /></span>
                          </div>
                          <em>${r.goal}골</em>
                        </div>
                      </c:if>
                    </c:forEach>
                  </div>

                  <c:if test="${not hasGoal}">
                    <div class="md-record-empty">득점자가 없습니다.</div>
                  </c:if>
                </div>

                <%-- 도움 --%>
                <div class="md-record-group">
                  <div class="md-record-group-title">도움</div>

                  <c:set var="hasAssist" value="false" />

                  <div class="md-record-list">
                    <c:forEach var="r" items="${playerRecordList}">
                      <c:if test="${r.assist > 0}">
                        <c:set var="hasAssist" value="true" />
                        <div class="md-record-item">
                          <div>
                            <strong><c:out value="${r.name}" /></strong>
                            <span><c:out value="${r.club_name}" /></span>
                          </div>
                          <em>${r.assist}도움</em>
                        </div>
                      </c:if>
                    </c:forEach>
                  </div>

                  <c:if test="${not hasAssist}">
                    <div class="md-record-empty">도움 기록이 없습니다.</div>
                  </c:if>
                </div>

                <%-- 경고 / 퇴장 --%>
                <div class="md-record-group">
                  <div class="md-record-group-title">카드</div>

                  <c:set var="hasCard" value="false" />

                  <div class="md-record-list">
                    <c:forEach var="r" items="${playerRecordList}">
                      <c:if test="${r.yellow_cards > 0 or r.red_cards > 0}">
                        <c:set var="hasCard" value="true" />
                        <div class="md-record-item">
                          <div>
                            <strong><c:out value="${r.name}" /></strong>
                            <span><c:out value="${r.club_name}" /></span>
                          </div>
                          <em>
                            <c:if test="${r.yellow_cards > 0}">
                              경고 ${r.yellow_cards}
                            </c:if>
                            <c:if test="${r.red_cards > 0}">
                              퇴장 ${r.red_cards}
                            </c:if>
                          </em>
                        </div>
                      </c:if>
                    </c:forEach>
                  </div>

                  <c:if test="${not hasCard}">
                    <div class="md-record-empty">카드 기록이 없습니다.</div>
                  </c:if>
                </div>

              </div>
            </c:otherwise>
          </c:choose>
        </div>
      </c:if>

      <div class="md-panel">
        <div class="md-panel-head">
          <h2>참가 인원</h2>
          <span>ROSTER</span>
        </div>
        <%-- MOM / 매너 투표 --%>
		<c:if test="${detail.status == 3 and isParticipant}">
		  <div class="md-panel md-vote-panel">
		    <div class="md-panel-head">
		      <h2>경기 투표</h2>
		      <span>VOTE</span>
		    </div>
		
		    <div class="md-vote-wrap">
		
		      <%-- MOM 투표 --%>
		      <div class="md-vote-box">
		        <div class="md-vote-title">
		          <span>MOM VOTE</span>
		          <strong>오늘의 MOM</strong>
		          <p>전체 참가 선수 중 가장 인상 깊었던 선수를 선택하세요.</p>
		        </div>
		
		        <c:choose>
		          <c:when test="${hasMomVoted}">
		            <div class="md-vote-complete">
		              <strong>MOM 투표 완료</strong>
		              <p>이미 이 경기의 MOM 투표를 완료했습니다.</p>
		            </div>
		          </c:when>
		
		          <c:when test="${empty momVoteTargetList}">
		            <div class="md-vote-empty">
		              투표 가능한 선수가 없습니다.
		            </div>
		          </c:when>
		
		          <c:otherwise>
		            <form method="post"
		                  action="${ctx}/vote/mom.do"
		                  class="md-vote-form"
		                  onsubmit="return confirm('MOM 투표를 완료하시겠습니까?');">
		
		              <input type="hidden" name="match_num" value="${detail.match_num}">
		
		              <div class="md-vote-player-list">
		                <c:forEach var="p" items="${momVoteTargetList}">
		                  <label class="md-vote-player">
		                    <input type="radio"
		                           name="target_user_num"
		                           value="${p.user_num}"
		                           required>
		
		                    <div class="md-vote-player-img">
		                      <c:choose>
		                        <c:when test="${not empty p.profile_image}">
  <c:choose>
    <c:when test="${fn:startsWith(p.profile_image, 'http://') or fn:startsWith(p.profile_image, 'https://')}">
      <c:set var="voteProfileSrc" value="${p.profile_image}" />
    </c:when>
    <c:when test="${fn:startsWith(p.profile_image, '/')}">
      <c:set var="voteProfileSrc" value="${ctx}${p.profile_image}" />
    </c:when>
    <c:otherwise>
      <c:set var="voteProfileSrc" value="${ctx}/upload/${p.profile_image}" />
    </c:otherwise>
  </c:choose>
  <img src="${voteProfileSrc}" alt="프로필"
       onerror="this.onerror=null; this.src='${ctx}/images/default-profile.svg';">
</c:when>
		                        <c:otherwise>
		                          <span>U</span>
		                        </c:otherwise>
		                      </c:choose>
		                    </div>
		
		                    <div class="md-vote-player-info">
		                      <strong><c:out value="${p.name}" /></strong>
		                      <span><c:out value="${p.club_name}" /></span>
		                    </div>
		                  </label>
		                </c:forEach>
		              </div>
		
		              <button type="submit" class="md-vote-btn mom">
		                MOM 투표하기
		              </button>
		            </form>
		          </c:otherwise>
		        </c:choose>
		
		        <c:if test="${not empty momVoteResultList}">
		          <div class="md-vote-result">
		            <div class="md-vote-result-title">MOM 투표 현황</div>
		
		            <c:forEach var="r" items="${momVoteResultList}" varStatus="st">
		              <div class="md-vote-result-row">
		                <span class="rank">${st.count}</span>
		                <strong><c:out value="${r.name}" /></strong>
		                <em>${r.vote_count}표</em>
		              </div>
		            </c:forEach>
		          </div>
		        </c:if>
		      </div>
		
		      <%-- 매너 투표 --%>
		      <div class="md-vote-box">
		        <div class="md-vote-title">
		          <span>MANNER VOTE</span>
		          <strong>매너 플레이어</strong>
		          <p>상대팀 선수 중 가장 매너가 좋았던 선수를 선택하세요.</p>
		        </div>
		
		        <c:choose>
		          <c:when test="${hasMannerVoted}">
		            <div class="md-vote-complete">
		              <strong>매너 투표 완료</strong>
		              <p>이미 이 경기의 매너 투표를 완료했습니다.</p>
		            </div>
		          </c:when>
		
		          <c:when test="${empty mannerVoteTargetList}">
		            <div class="md-vote-empty">
		              투표 가능한 상대팀 선수가 없습니다.
		            </div>
		          </c:when>
		
		          <c:otherwise>
		            <form method="post"
		                  action="${ctx}/vote/manner.do"
		                  class="md-vote-form"
		                  onsubmit="return confirm('매너 투표를 완료하시겠습니까?');">
		
		              <input type="hidden" name="match_num" value="${detail.match_num}">
		
		              <div class="md-vote-player-list">
		                <c:forEach var="p" items="${mannerVoteTargetList}">
		                  <label class="md-vote-player">
		                    <input type="radio"
		                           name="target_user_id"
		                           value="${p.user_num}"
		                           required>
		
		                    <div class="md-vote-player-img">
		                      <c:choose>
		                        <c:when test="${not empty p.profile_image}">
  <c:choose>
    <c:when test="${fn:startsWith(p.profile_image, 'http://') or fn:startsWith(p.profile_image, 'https://')}">
      <c:set var="voteProfileSrc" value="${p.profile_image}" />
    </c:when>
    <c:when test="${fn:startsWith(p.profile_image, '/')}">
      <c:set var="voteProfileSrc" value="${ctx}${p.profile_image}" />
    </c:when>
    <c:otherwise>
      <c:set var="voteProfileSrc" value="${ctx}/upload/${p.profile_image}" />
    </c:otherwise>
  </c:choose>
  <img src="${voteProfileSrc}" alt="프로필"
       onerror="this.onerror=null; this.src='${ctx}/images/default-profile.svg';">
</c:when>
		                        <c:otherwise>
		                          <span>U</span>
		                        </c:otherwise>
		                      </c:choose>
		                    </div>
		
		                    <div class="md-vote-player-info">
		                      <strong><c:out value="${p.name}" /></strong>
		                      <span><c:out value="${p.club_name}" /></span>
		                    </div>
		                  </label>
		                </c:forEach>
		              </div>
		
		              <button type="submit" class="md-vote-btn manner">
		                매너 투표하기
		              </button>
		            </form>
		          </c:otherwise>
		        </c:choose>
		
		        <c:if test="${not empty mannerVoteResultList}">
		          <div class="md-vote-result">
		            <div class="md-vote-result-title">매너 투표 현황</div>
		
		            <c:forEach var="r" items="${mannerVoteResultList}" varStatus="st">
		              <div class="md-vote-result-row">
		                <span class="rank">${st.count}</span>
		                <strong><c:out value="${r.name}" /></strong>
		                <em>${r.vote_count}표</em>
		              </div>
		            </c:forEach>
		          </div>
		        </c:if>
		      </div>
		
		    </div>
		  </div>
		</c:if>

        <div class="md-roster-wrap">

          <div class="md-roster-box">
            <div class="md-roster-title">
              <span>HOME</span>
              <strong><c:out value="${detail.home_name}" /></strong>
            </div>

            <c:choose>
              <c:when test="${empty homeList}">
                <div class="md-empty">아직 확정된 참가자가 없습니다.</div>
              </c:when>
              <c:otherwise>
                <div class="md-player-list">
                  <c:forEach var="p" items="${homeList}">
                    <div class="md-player">
                      <div class="md-player-img">
                        <c:choose>
                          <c:when test="${not empty p.profile_image}">
                            <c:choose>
                              <c:when test="${fn:startsWith(p.profile_image, 'http://') or fn:startsWith(p.profile_image, 'https://')}">
                                <c:set var="playerProfileSrc" value="${p.profile_image}" />
                              </c:when>
                              <c:when test="${fn:startsWith(p.profile_image, '/')}">
                                <c:set var="playerProfileSrc" value="${ctx}${p.profile_image}" />
                              </c:when>
                              <c:when test="${fn:startsWith(p.profile_image, 'upload/') or fn:startsWith(p.profile_image, 'uploads/')}">
                                <c:set var="playerProfileSrc" value="${ctx}/${p.profile_image}" />
                              </c:when>
                              <c:otherwise>
                                <c:set var="playerProfileSrc" value="${ctx}/upload/${p.profile_image}" />
                              </c:otherwise>
                            </c:choose>
                            <img src="${playerProfileSrc}" alt="프로필"
                                 onerror="this.remove();this.parentElement.innerHTML='<span>U</span>';">
                          </c:when>
                          <c:otherwise>
                            <span>U</span>
                          </c:otherwise>
                        </c:choose>
                      </div>
                      <div class="md-player-name">
                        <c:out value="${p.nickname}" />
                      </div>
                    </div>
                  </c:forEach>
                </div>
              </c:otherwise>
            </c:choose>
          </div>

          <div class="md-roster-box">
            <div class="md-roster-title">
              <span>AWAY</span>
              <strong>
                <c:choose>
                  <c:when test="${empty detail.away_name}">상대팀 모집중</c:when>
                  <c:otherwise><c:out value="${detail.away_name}" /></c:otherwise>
                </c:choose>
              </strong>
            </div>

            <c:choose>
              <c:when test="${empty detail.away_name}">
                <div class="md-empty">아직 상대팀이 확정되지 않았습니다.</div>
              </c:when>
              <c:when test="${empty awayList}">
                <div class="md-empty">아직 확정된 참가자가 없습니다.</div>
              </c:when>
              <c:otherwise>
                <div class="md-player-list">
                  <c:forEach var="p" items="${awayList}">
                    <div class="md-player">                      <%-- ✅ 수정: md-player div 추가 --%>
                      <div class="md-player-img">
                        <c:choose>
                          <c:when test="${not empty p.profile_image}">
                            <c:choose>
                              <c:when test="${fn:startsWith(p.profile_image, 'http://') or fn:startsWith(p.profile_image, 'https://')}">
                                <c:set var="playerProfileSrc" value="${p.profile_image}" />
                              </c:when>
                              <c:when test="${fn:startsWith(p.profile_image, '/')}">
                                <c:set var="playerProfileSrc" value="${ctx}${p.profile_image}" />
                              </c:when>
                              <c:when test="${fn:startsWith(p.profile_image, 'upload/') or fn:startsWith(p.profile_image, 'uploads/')}">
                                <c:set var="playerProfileSrc" value="${ctx}/${p.profile_image}" />
                              </c:when>
                              <c:otherwise>
                                <c:set var="playerProfileSrc" value="${ctx}/upload/${p.profile_image}" />
                              </c:otherwise>
                            </c:choose>
                            <img src="${playerProfileSrc}" alt="프로필"
                                 onerror="this.remove();this.parentElement.innerHTML='<span>U</span>';">
                          </c:when>
                          <c:otherwise>
                            <span>U</span>
                          </c:otherwise>
                        </c:choose>
                      </div>
                      <div class="md-player-name">
                        <c:out value="${p.nickname}" />
                      </div>
                    </div>                                       <%-- ✅ 수정: md-player div 닫기 --%>
                  </c:forEach>
                </div>
              </c:otherwise>
            </c:choose>
          </div>

        </div>
      </div>

    </div>

    <aside class="md-side-col">

      <div class="md-side-card">
        <div class="md-side-title">심판 정보</div>

        <c:choose>
          <c:when test="${not empty detail.ref_nickname}">
            <div class="md-ref-name">
              <span>REF</span>
              <strong><c:out value="${detail.ref_nickname}" /></strong>
            </div>
          </c:when>
          <c:otherwise>
            <div class="md-empty small">배정된 심판이 없습니다.</div>
          </c:otherwise>
        </c:choose>
      </div>

      <div class="md-side-card">
        <div class="md-side-title">경기 상태</div>

        <div class="md-status-flow">
          <div class="md-flow-item ${detail.status == 1 ? 'on' : ''}">
            <span></span>
            모집중
          </div>
          <div class="md-flow-item ${detail.status == 2 ? 'on' : ''}">
            <span></span>
            확정
          </div>
          <div class="md-flow-item ${detail.status == 3 ? 'on' : ''}">
            <span></span>
            종료
          </div>
        </div>
      </div>

      <c:if test="${detail.home_num == club_num && role == 2}">
        <div class="md-side-card md-owner-card">
          <div class="md-side-title">매치 관리</div>

          <a href="${ctx}/com/match/matchUpdateStadium.do?match_num=${detail.match_num}"
             class="md-owner-btn edit">
            ✏️ 경기 수정하기
          </a>
          <script>
            const edit = document.querySelector('.edit');
            edit.addEventListener('click', function(event) {
              if (${detail.status != 1}) {
                alert('이미 경기가 확정되어 수정할 수 없습니다.');
                event.preventDefault();
              }
            });
          </script>

          <input type="button" class="md-owner-btn delete" value="🗑 경기 삭제하기">
          <script>
            const delete_match = document.querySelector('.delete');
            delete_match.addEventListener('click', function(event) {
              let choice = confirm('경기를 삭제하시겠습니까?');
              if (choice) {
                if (${detail.status != 1}) {
                  alert('이미 경기가 확정되어 수정할 수 없습니다.');
                  event.preventDefault();
                } else {
                  location.replace('matchDelete.do?match_num=${detail.match_num}');
                }
              }
            });
          </script>
        </div>
      </c:if>

    </aside>

  </section>

</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
