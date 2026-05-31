<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"  uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%--
  ════════════════════════════════════════════════════════════════
   TEAM-LIST · teamList.jsp
   팀 찾기 목록 페이지 (URL: /com/team/list.do, GET)

   레이아웃: 좌사이드바(필터) + 우본문(그리드)
   사이드바: useSidebar 사용 안 함 — 페이지 내부에 필터 사이드바 직접 구성

   ▶ Action에서 설정해야 할 request attributes:
     - teamList    : List<ClubVO>  팀 목록
     - totalCount  : int           전체 팀 수
     - currentPage : int           현재 페이지
     - totalPages  : int           전체 페이지 수
     - myClub      : ClubVO        내 소속팀 (없으면 null)
     - myClubStat  : Map           내 팀 전적 {win, draw, loss, rate}
     - myClubMemberCount : int     내 팀 인원 수

   ▶ 필터 파라미터 (GET):
     - sType   : 1=축구, 2=풋살  (없으면 전체)
     - status  : 1=모집중        (없으면 전체)
     - sido    : 시/도
     - sigungu : 시/군/구
     - tier    : 1=Bronze…5=Diamond (없으면 전체)
     - sort    : recent(기본)|member|name
     - keyword : 팀명 검색어
     - page    : 페이지 번호 (기본 1)
  ════════════════════════════════════════════════════════════════
--%>
<c:set var="pageTitle"  value="클럽 찾기" />
<c:set var="useSidebar" value="user" />
<c:set var="hasSidebar" value="true" />
<c:set var="activeSide" value="club-list" />
<c:set var="pageCss"    value="team-list.css?v=2" />
<%-- 필터 파라미터 기본값 처리 --%>
<c:set var="pStatus"   value="${param.status}"  />
<c:set var="pSido"     value="${param.sido}"    />
<c:set var="pSigungu"  value="${param.sigungu}" />
<c:set var="pTier"     value="${param.tier}"    />
<c:set var="pSort"     value="${empty param.sort ? 'recent' : param.sort}" />
<c:set var="pKeyword"  value="${param.keyword}" />
<c:set var="pPage"     value="${empty param.page ? 1 : param.page}" />
<c:set var="ctx"       value="${pageContext.request.contextPath}" />

<%@ include file="/WEB-INF/views/common/header_dashboard.jsp" %>

<%-- ══════════════════ 팀 찾기 페이지 ══════════════════ --%>
<div class="team-page team-page-dashboard">

  <%-- ─ 필터 사이드바 ─ --%>
  <aside class="team-sidebar">

    <%-- 모집 상태 --%>
    <c:set var="statusToggle1" value="${pStatus eq '1' ? '' : '1'}" />
    <c:set var="statusToggle2" value="${pStatus eq '2' ? '' : '2'}" />
    <div class="fg">
      <div class="fg-label">모집 상태</div>
      <div class="status-list">
        <button type="button" class="st-btn ${pStatus eq '1' ? 'on' : ''}"
                onclick="setFilter('status', '${statusToggle1}')">
          <span class="st-dot" style="background:#00CC44"></span>
          <span class="st-lbl">모집중</span>
          <span class="st-cnt">${recruitingCount}</span>
        </button>
        <button type="button" class="st-btn ${pStatus eq '2' ? 'on' : ''}"
                onclick="setFilter('status', '${statusToggle2}')">
          <span class="st-dot" style="background: red"></span>
          <span class="st-lbl">모집마감</span>
          <span class="st-cnt">${closedCount}</span>
        </button>
      </div>
    </div>

    <%-- 지역 --%>
    <div class="fg">
      <div class="fg-label">지역</div>
      <select class="f-sel" id="sel-sido" onchange="setFilter('sido', this.value)">
        <option value="">시/도 전체</option>
        <option value="서울특별시"  ${pSido eq '서울특별시'  ? 'selected' : ''}>서울특별시</option>
        <option value="경기도"      ${pSido eq '경기도'      ? 'selected' : ''}>경기도</option>
        <option value="인천광역시"  ${pSido eq '인천광역시'  ? 'selected' : ''}>인천광역시</option>
        <option value="부산광역시"  ${pSido eq '부산광역시'  ? 'selected' : ''}>부산광역시</option>
        <option value="대구광역시"  ${pSido eq '대구광역시'  ? 'selected' : ''}>대구광역시</option>
        <option value="광주광역시"  ${pSido eq '광주광역시'  ? 'selected' : ''}>광주광역시</option>
        <option value="대전광역시"  ${pSido eq '대전광역시'  ? 'selected' : ''}>대전광역시</option>
        <option value="울산광역시"  ${pSido eq '울산광역시'  ? 'selected' : ''}>울산광역시</option>
        <option value="세종특별자치시" ${pSido eq '세종특별자치시' ? 'selected' : ''}>세종특별자치시</option>
        <option value="강원도"      ${pSido eq '강원도'      ? 'selected' : ''}>강원도</option>
        <option value="충청북도"    ${pSido eq '충청북도'    ? 'selected' : ''}>충청북도</option>
        <option value="충청남도"    ${pSido eq '충청남도'    ? 'selected' : ''}>충청남도</option>
        <option value="전라북도"    ${pSido eq '전라북도'    ? 'selected' : ''}>전라북도</option>
        <option value="전라남도"    ${pSido eq '전라남도'    ? 'selected' : ''}>전라남도</option>
        <option value="경상북도"    ${pSido eq '경상북도'    ? 'selected' : ''}>경상북도</option>
        <option value="경상남도"    ${pSido eq '경상남도'    ? 'selected' : ''}>경상남도</option>
        <option value="제주특별자치도" ${pSido eq '제주특별자치도' ? 'selected' : ''}>제주특별자치도</option>
      </select>
      <select class="f-sel" id="sel-sigungu" onchange="setFilter('sigungu', this.value)">
        <option value="">시/군/구 전체</option>
        <%-- 동적 옵션은 JS로 로드하거나, Action에서 sigunguList 제공 --%>
        <c:if test="${not empty sigunguList}">
          <c:forEach var="gu" items="${sigunguList}">
            <option value="${gu}" ${pSigungu eq gu ? 'selected' : ''}>${gu}</option>
          </c:forEach>
        </c:if>
      </select>
    </div>

    <%-- 팀 평균 티어 --%>
    <div class="fg">
      <div class="fg-label">팀 평균 티어</div>
      <div class="tier-chips">
        <button type="button" class="tc-chip t-all ${empty pTier ? 'on' : ''}"
                onclick="setFilter('tier','')">전체</button>
        <button type="button" class="tc-chip t-b ${pTier eq '1' ? 'on' : ''}"
                onclick="setFilter('tier','1')">Bronze</button>
        <button type="button" class="tc-chip t-s ${pTier eq '2' ? 'on' : ''}"
                onclick="setFilter('tier','2')">Silver</button>
        <button type="button" class="tc-chip t-g ${pTier eq '3' ? 'on' : ''}"
                onclick="setFilter('tier','3')">Gold</button>
        <button type="button" class="tc-chip t-p ${pTier eq '4' ? 'on' : ''}"
                onclick="setFilter('tier','4')">Platinum</button>
        <button type="button" class="tc-chip t-d ${pTier eq '5' ? 'on' : ''}"
                onclick="setFilter('tier','5')">Diamond</button>
      </div>
    </div>

    <%-- 정렬 --%>
    <div class="fg">
      <div class="fg-label">정렬</div>
      <div class="sort-chips">
        <button type="button" class="sort-chip ${pSort eq 'recent' ? 'on' : ''}"
                onclick="setFilter('sort','recent')">최근 활동순</button>
        <button type="button" class="sort-chip ${pSort eq 'member' ? 'on' : ''}"
                onclick="setFilter('sort','member')">팀원 수</button>
        <button type="button" class="sort-chip ${pSort eq 'name'   ? 'on' : ''}"
                onclick="setFilter('sort','name')">이름순</button>
      </div>
    </div>

    <button type="button" class="reset-btn" onclick="resetFilters()">
      <span>↺</span> 필터 초기화
    </button>

  </aside><%-- /team-sidebar --%>

  <%-- ─ 메인 콘텐츠 ─ --%>
  <div class="team-main">

    <%-- 상단 바 --%>
    <div class="team-top-bar">
      <div class="team-top-left">
        <h1 class="team-page-title">클럽 찾기</h1>
        <span class="team-result-cnt">
          총 <span class="n">${totalCount}</span>개의 팀
        </span>
      </div>
      <c:if test="${not empty sessionScope.loginUser}">
        <c:choose>
          <c:when test="${empty myClub}">
            <%-- 소속팀 없는 경우: 팀 만들기 --%>
            <a class="btn-team-create" href="${ctx}/user/team/createForm.do">+ 팀 만들기</a>
          </c:when>
          <c:otherwise>
            <%-- 소속팀 있는 경우: 팀 만들기 비활성 or 숨김 --%>
          </c:otherwise>
        </c:choose>
      </c:if>
      <c:if test="${empty sessionScope.loginUser}">
        <a class="btn-team-create" href="${ctx}/users/loginUserForm.do">+ 팀 만들기</a>
      </c:if>
    </div>

    <%-- 검색바 --%>
    <form method="get" action="${ctx}/user/team/list.do" id="searchForm">
      <%-- 현재 필터값 hidden으로 유지 --%>
      <input type="hidden" name="status"  value="${pStatus}"  />
      <input type="hidden" name="sido"    value="${pSido}"    />
      <input type="hidden" name="sigungu" value="${pSigungu}" />
      <input type="hidden" name="tier"    value="${pTier}"    />
      <input type="hidden" name="sort"    value="${pSort}"    />
      <input type="hidden" name="page"    value="1"           />
      <div class="team-search-bar">
        <input class="team-search-input" type="text" name="keyword"
               value="${pKeyword}"
               placeholder="팀명으로 검색하세요">
        <div class="team-search-divider"></div>
        <button type="submit" class="team-search-btn">🔍 &nbsp;검색</button>
      </div>
    </form>
    <%-- 적용된 필터 --%>
	<div class="team-af-row">
	  <span class="team-af-lbl">적용된 필터</span>
	
	  <c:if test="${not empty pStatus}">
	    <button type="button" class="team-af-tag" onclick="setFilter('status','')">
	      <c:choose>
	        <c:when test="${pStatus eq '1'}">모집중</c:when>
	        <c:when test="${pStatus eq '2'}">모집마감</c:when>
	      </c:choose>
	      <span class="team-af-rm">✕</span>
	    </button>
	  </c:if>
	
	  <c:if test="${not empty pSido}">
	    <button type="button" class="team-af-tag" onclick="setFilter('sido','')">
	      <c:out value="${pSido}" />
	      <span class="team-af-rm">✕</span>
	    </button>
	  </c:if>
	
	  <c:if test="${not empty pSigungu}">
	    <button type="button" class="team-af-tag" onclick="setFilter('sigungu','')">
	      <c:out value="${pSigungu}" />
	      <span class="team-af-rm">✕</span>
	    </button>
	  </c:if>
	
	  <c:if test="${not empty pTier}">
	    <button type="button" class="team-af-tag" onclick="setFilter('tier','')">
	      <c:choose>
	        <c:when test="${pTier eq '1'}">Bronze</c:when>
	        <c:when test="${pTier eq '2'}">Silver</c:when>
	        <c:when test="${pTier eq '3'}">Gold</c:when>
	        <c:when test="${pTier eq '4'}">Platinum</c:when>
	        <c:when test="${pTier eq '5'}">Diamond</c:when>
	      </c:choose>
	      <span class="team-af-rm">✕</span>
	    </button>
	  </c:if>
	
	  <c:if test="${not empty pKeyword}">
		  <button type="button" class="team-af-tag" onclick="location.href='${ctx}/user/team/list.do'">
		    검색어: <c:out value="${pKeyword}" />
		    <span class="team-af-rm">✕</span>
		  </button>
		</c:if>
	</div>

    <%-- 내 소속팀 배너 (로그인 + 소속팀 있는 경우) --%>
    <c:if test="${not empty sessionScope.loginUser and not empty myClub}">
      <a class="my-team-banner" href="${ctx}/user/dashboard.do">
        <div class="mtb-left">
          <span class="mtb-tag">내 소속팀</span>
          <div class="mtb-logo">
			  <c:choose>
			    <c:when test="${not empty myClub.photo}">
			
			      <c:choose>
			        <%-- 외부 URL --%>
			        <c:when test="${fn:startsWith(myClub.photo, 'http://') or fn:startsWith(myClub.photo, 'https://')}">
			          <c:set var="myClubPhotoSrc" value="${myClub.photo}" />
			        </c:when>
			
			        <%-- /upload/a.png, /uploads/club/a.png --%>
			        <c:when test="${fn:startsWith(myClub.photo, '/')}">
			          <c:set var="myClubPhotoSrc" value="${ctx}${myClub.photo}" />
			        </c:when>
			
			        <%-- upload/a.png, uploads/club/a.png --%>
			        <c:when test="${fn:startsWith(myClub.photo, 'upload/') or fn:startsWith(myClub.photo, 'uploads/')}">
			          <c:set var="myClubPhotoSrc" value="${ctx}/${myClub.photo}" />
			        </c:when>
			
			        <%-- a.png 파일명만 있는 경우: 기존 FileUtil 기준 /upload 폴더 --%>
			        <c:otherwise>
			          <c:set var="myClubPhotoSrc" value="${ctx}/upload/${myClub.photo}" />
			        </c:otherwise>
			      </c:choose>
			
			      <img src="${myClubPhotoSrc}" alt="${myClub.name}"
			           style="width:100%;height:100%;border-radius:50%;object-fit:cover;"
			           onerror="this.remove();this.parentElement.textContent='⚽';">
			
			    </c:when>
			    <c:otherwise>🔵</c:otherwise>
			  </c:choose>
			</div>
          <div>
            <div class="mtb-name"><c:out value="${myClub.name}"/></div>
            <div class="mtb-meta">
              <span>📍 <c:out value="${myClub.region}"/></span>
              <span>팀원 <c:out value="${myClubMemberCount}"/>명</span>
              <c:choose>
                <c:when test="${myClub.tier_score >= 1500}">
                  <span class="tier-sm" style="border-color:rgba(201,255,0,.4);color:var(--bs-lime);background:rgba(201,255,0,.06)">Diamond</span>
                </c:when>
                <c:when test="${myClub.tier_score >= 1000}">
                  <span class="tier-sm" style="border-color:rgba(0,206,209,.4);color:#00CED1;background:rgba(0,206,209,.06)">Platinum</span>
                </c:when>
                <c:when test="${myClub.tier_score >= 600}">
                  <span class="tier-sm" style="border-color:rgba(255,215,0,.4);color:#FFD700;background:rgba(255,215,0,.06)">Gold</span>
                </c:when>
                <c:when test="${myClub.tier_score >= 300}">
                  <span class="tier-sm" style="border-color:rgba(192,192,192,.4);color:#C0C0C0;background:rgba(192,192,192,.06)">Silver</span>
                </c:when>
                <c:otherwise>
                  <span class="tier-sm" style="border-color:rgba(205,127,50,.4);color:#cd7f32;background:rgba(205,127,50,.06)">Bronze</span>
                </c:otherwise>
              </c:choose>
            </div>
          </div>
        </div>
        <c:if test="${not empty myClubStat}">
          <div class="mtb-mid">
            <div class="mtb-stat">
              <div class="mtbs-val w">${myClubStat.win}</div>
              <div class="mtbs-lbl">승</div>
            </div>
            <div class="mtb-stat">
              <div class="mtbs-val d">${myClubStat.draw}</div>
              <div class="mtbs-lbl">무</div>
            </div>
            <div class="mtb-stat">
              <div class="mtbs-val l">${myClubStat.loss}</div>
              <div class="mtbs-lbl">패</div>
            </div>
            <div class="mtb-stat">
              <div class="mtbs-val rate">${myClubStat.rate}%</div>
              <div class="mtbs-lbl">승률</div>
            </div>
          </div>
        </c:if>
        <div class="mtb-right">
          <button type="button" class="btn-my-team">팀 관리 →</button>
        </div>
      </a>
    </c:if>

    <%-- 팀 그리드 --%>
    <div class="team-grid">
      <c:choose>
        <c:when test="${empty teamList}">
          <%-- 결과 없음 --%>
          <div class="team-empty">
            <div class="team-empty-icon">⚽</div>
            <div class="team-empty-msg">조건에 맞는 팀이 없습니다</div>
          </div>
        </c:when>
        <c:otherwise>
          <c:forEach var="club" items="${teamList}">
            <a class="team-card" href="${ctx}/com/team/detail.do?club_num=${club.club_num}">

              <%-- 카드 헤더: 종목 + 모집상태 --%>
              <div class="tc-head">
              	<span class="tc-sport">🏟 클럽</span>
                <c:choose>
                  <c:when test="${club.status eq 1}">
                    <span class="rec-bdg bdg-open">
                      <span class="rec-dot"></span>모집중
                    </span>
                  </c:when>
                  <c:otherwise>
                    <span class="rec-bdg bdg-closed">
                      <span class="rec-dot"></span>모집마감
                    </span>
                  </c:otherwise>
                </c:choose>
              </div>

              <%-- 카드 바디 --%>
              <div class="tc-body">

                <%-- 팀 정보 --%>
                <div class="tc-identity">
                  <div class="tc-logo">
				  <c:choose>
				    <c:when test="${not empty club.photo}">
				
				      <c:choose>
				        <%-- 외부 URL --%>
				        <c:when test="${fn:startsWith(club.photo, 'http://') or fn:startsWith(club.photo, 'https://')}">
				          <c:set var="clubPhotoSrc" value="${club.photo}" />
				        </c:when>
				
				        <%-- /upload/a.png, /uploads/club/a.png --%>
				        <c:when test="${fn:startsWith(club.photo, '/')}">
				          <c:set var="clubPhotoSrc" value="${ctx}${club.photo}" />
				        </c:when>
				
				        <%-- upload/a.png, uploads/club/a.png --%>
				        <c:when test="${fn:startsWith(club.photo, 'upload/') or fn:startsWith(club.photo, 'uploads/')}">
				          <c:set var="clubPhotoSrc" value="${ctx}/${club.photo}" />
				        </c:when>
				
				        <%-- a.png 파일명만 있는 경우: 기존 FileUtil 기준 /upload 폴더 --%>
				        <c:otherwise>
				          <c:set var="clubPhotoSrc" value="${ctx}/upload/${club.photo}" />
				        </c:otherwise>
				      </c:choose>
				
				      <img src="${clubPhotoSrc}" alt="${club.name}"
				           style="width:100%;height:100%;border-radius:50%;object-fit:cover;"
				           onerror="this.remove();this.parentElement.textContent='⚽';">
				
				    </c:when>
				    <c:otherwise>⚽</c:otherwise>
				  </c:choose>
				</div>
                  <div class="tc-info">
                    <div class="tc-name"><c:out value="${club.name}"/></div>
                    <div class="tc-region">📍 <c:out value="${club.region}"/></div>
                    <div class="tc-tags">
                      <c:choose>
                        <c:when test="${club.tier_score >= 1500}">
                          <span class="tier-sm" style="border-color:rgba(201,255,0,.4);color:var(--bs-lime);background:rgba(201,255,0,.06)">Diamond</span>
                        </c:when>
                        <c:when test="${club.tier_score >= 1000}">
                          <span class="tier-sm" style="border-color:rgba(0,206,209,.4);color:#00CED1;background:rgba(0,206,209,.06)">Platinum</span>
                        </c:when>
                        <c:when test="${club.tier_score >= 600}">
                          <span class="tier-sm" style="border-color:rgba(255,215,0,.4);color:#FFD700;background:rgba(255,215,0,.06)">Gold</span>
                        </c:when>
                        <c:when test="${club.tier_score >= 300}">
                          <span class="tier-sm" style="border-color:rgba(192,192,192,.4);color:#C0C0C0;background:rgba(192,192,192,.06)">Silver</span>
                        </c:when>
                        <c:otherwise>
                          <span class="tier-sm" style="border-color:rgba(205,127,50,.4);color:#cd7f32;background:rgba(205,127,50,.06)">Bronze</span>
                        </c:otherwise>
                      </c:choose>
                    </div>
                  </div>
                </div>

                <%-- 전적 --%>
                <div class="tc-record">
                  <div class="tc-rec-item">
                    <div class="rec-val rec-w">${club.win}</div>
                    <div class="rec-lbl">승</div>
                  </div>
                  <div class="tc-rec-item">
                    <div class="rec-val rec-d">${club.draw}</div>
                    <div class="rec-lbl">무</div>
                  </div>
                  <div class="tc-rec-item">
                    <div class="rec-val rec-l">${club.loss}</div>
                    <div class="rec-lbl">패</div>
                  </div>
                </div>

                <%-- 팀원 목록 --%>
                <div class="tc-members">
                  <div class="tc-member-avatars">
                    <c:forEach var="mem" items="${club.memberList}" varStatus="st">
                      <c:if test="${st.index < 4}">
                        <div class="tc-av ${st.index eq 0 ? 'ldr' : ''}">
                          ${fn:substring(mem.nickname, 0, 1)}
                        </div>
                      </c:if>
                    </c:forEach>
                    <c:if test="${club.memberCount > 4}">
                      <div class="tc-av more">+${club.memberCount - 4}</div>
                    </c:if>
                  </div>
                  <span class="tc-member-cnt">${club.memberCount}명</span>
                </div>

              </div><%-- /tc-body --%>

              <%-- 카드 푸터 --%>
              <div class="tc-foot">
                <span class="tc-founded">창단 ${club.created_at}</span>
                <c:choose>
				  <%-- 내 팀 --%>
				  <c:when test="${not empty myClub and club.club_num eq myClub.club_num}">
				    <button type="button" class="tc-cta out"
				            onclick="event.preventDefault();location.href='${ctx}/com/team/detail.do?club_num=${club.club_num}'">
				      내 팀 보기
				    </button>
				  </c:when>
				
				  <%-- 이미 다른 팀 소속 --%>
				  <c:when test="${not empty myClub}">
				    <button type="button" class="tc-cta out"
				            onclick="event.preventDefault();location.href='${ctx}/com/team/detail.do?club_num=${club.club_num}'">
				      상세 보기
				    </button>
				  </c:when>
				
					<%-- 무소속 + 모집중 --%>
					<c:when test="${club.status eq 1 and empty myClub}">
					  <c:choose>
					
					    <%-- 로그인 + 이미 가입 신청 대기중 --%>
					    <c:when test="${not empty sessionScope.loginUser and club.pendingJoinRequest}">
					      <button type="button"
					              class="tc-cta wait"
					              aria-disabled="true"
					              onclick="event.preventDefault(); event.stopPropagation(); return false;">
					        신청 대기중
					      </button>
					    </c:when>
					
					    <%-- 로그인 + 아직 신청 안 함: 가입 신청 모달 오픈 --%>
					    <c:when test="${not empty sessionScope.loginUser}">
					      <button type="button"
					              class="tc-cta pri js-open-join-modal"
					              data-club-num="${club.club_num}"
					              onclick="event.preventDefault(); event.stopPropagation(); return false;">
					        가입 신청
					      </button>
					    </c:when>
					
					    <%-- 비로그인 상태: 로그인 페이지로 이동 --%>
					    <c:otherwise>
					      <button type="button"
					              class="tc-cta pri"
					              onclick="event.preventDefault(); event.stopPropagation(); location.href='${ctx}/users/loginUserForm.do';">
					        로그인 후 신청
					      </button>
					    </c:otherwise>
					
					  </c:choose>
					</c:when>
				
				  <c:otherwise>
				    <button type="button" class="tc-cta out"
				            onclick="event.preventDefault();location.href='${ctx}/com/team/detail.do?club_num=${club.club_num}'">
				      상세 보기
				    </button>
				  </c:otherwise>
				</c:choose>
              </div>

            </a><%-- /team-card --%>
          </c:forEach>
        </c:otherwise>
      </c:choose>
    </div><%-- /team-grid --%>

    <%-- 페이지네이션 --%>
    <c:if test="${totalPages > 1}">
      <div class="team-pager">
        <%-- 이전 --%>
        <c:choose>
          <c:when test="${currentPage <= 1}">
            <span class="pg disabled">‹</span>
          </c:when>
          <c:otherwise>
            <a class="pg" href="${ctx}/user/team/list.do?${filterQuery}&page=${currentPage - 1}">‹</a>
          </c:otherwise>
        </c:choose>

        <%-- 페이지 번호 --%>
        <c:forEach var="i" begin="${startPage}" end="${endPage}">
          <a class="pg ${i eq currentPage ? 'on' : ''}"
             href="${ctx}/user/team/list.do?${filterQuery}&page=${i}">${i}</a>
        </c:forEach>

        <%-- 다음 --%>
        <c:choose>
          <c:when test="${currentPage >= totalPages}">
            <span class="pg disabled">›</span>
          </c:when>
          <c:otherwise>
            <a class="pg" href="${ctx}/user/team/list.do?${filterQuery}&page=${currentPage + 1}">›</a>
          </c:otherwise>
        </c:choose>
      </div>
    </c:if>

  </div><%-- /team-main --%>

</div><%-- /team-page --%>
<%-- 가입 신청 모달 --%>
<div class="team-join-modal join-modal" id="teamJoinModal" aria-hidden="true">
  <div class="team-join-backdrop join-modal-dim" data-join-close></div>

  <section class="team-join-dialog join-modal-box"
           role="dialog"
           aria-modal="true"
           aria-labelledby="teamJoinTitle">

    <div class="join-modal-head">
      <div>
        <div class="join-modal-kicker">CLUB JOIN REQUEST</div>
        <h3 id="teamJoinTitle">가입 신청</h3>
      </div>

      <button type="button"
              class="team-join-close join-modal-close"
              aria-label="가입 신청창 닫기"
              data-join-close>
        ×
      </button>
    </div>

    <form id="teamJoinApplyForm"
          class="team-join-form join-form"
          action="${ctx}/user/team/apply.do"
          method="post">

      <input type="hidden" name="club_num" id="joinClubNum">
      <input type="hidden" name="returnUrl" id="joinReturnUrl">

      <div class="join-target-club">
        <span>신청 클럽</span>
        <strong id="joinClubName">-</strong>
      </div>

      <label class="team-join-label join-label" for="joinRequestMessage">
        가입 신청 메시지
        <span>선택 · 최대 200자</span>
      </label>

      <textarea id="joinRequestMessage"
                name="requestMessage"
                class="team-join-textarea join-textarea"
                maxlength="200"
                placeholder="팀장에게 전달할 간단한 자기소개나 가입 사유를 입력하세요."></textarea>

      <div class="join-counter-row">
        <span>신청 후 팀장의 승인/거절 처리를 기다려주세요.</span>
        <strong id="joinMessageCounter">0 / 200</strong>
      </div>

      <div class="team-join-actions join-actions">
        <button type="button"
                class="team-join-btn join-btn ghost"
                data-join-close>
          취소
        </button>

        <button type="submit"
                class="team-join-btn join-btn primary">
          신청하기
        </button>
      </div>
    </form>
  </section>
</div>

<%-- 필터 이동 + 가입 신청 스크립트 --%>
<script>
(function() {

  /* 현재 URL 파라미터를 Map으로 읽어 오는 헬퍼 */
  function getParams() {
    var p = {};
    var query = location.search.replace(/^\?/, '');

    if (!query) {
      return p;
    }

    var parts = query.split('&');

    parts.forEach(function(kv) {
      if (!kv) return;

      var idx = kv.indexOf('=');

      if (idx < 0) {
        p[decodeURIComponent(kv)] = '';
        return;
      }

      var k = decodeURIComponent(kv.slice(0, idx));
      var v = decodeURIComponent(kv.slice(idx + 1));

      p[k] = v;
    });

    return p;
  }

  /* 특정 파라미터 1개를 바꿔서 페이지 1로 이동 */
  window.setFilter = function(key, value) {
    var p = getParams();

    if (value === '' || value === null || value === undefined) {
      delete p[key];
    } else {
      p[key] = value;
    }

    if (key === 'sido') {
      delete p['sigungu'];
    }

    p['page'] = '1';

    var qs = Object.keys(p).map(function(k) {
      return encodeURIComponent(k) + '=' + encodeURIComponent(p[k]);
    }).join('&');

    location.href = '${ctx}/user/team/list.do' + (qs ? '?' + qs : '');
  };

  /* 필터 전체 초기화 */
  window.resetFilters = function() {
    location.href = '${ctx}/user/team/list.do';
  };

  /* 가입 신청 모달 요소 */
  var joinModal = document.getElementById('teamJoinModal');
  var joinForm = document.getElementById('teamJoinApplyForm');
  var joinClubNum = document.getElementById('joinClubNum');
  var joinClubName = document.getElementById('joinClubName');
  var joinReturnUrl = document.getElementById('joinReturnUrl');
  var joinMessage = document.getElementById('joinRequestMessage');
  var joinCounter = document.getElementById('joinMessageCounter');

  function openJoinModal(button) {
    if (!joinModal || !button) {
      return;
    }

    var clubNum = button.getAttribute('data-club-num');

    if (!clubNum) {
      alert('클럽 정보를 찾을 수 없습니다.');
      return;
    }

    var card = button.closest('.team-card');
    var nameEl = card ? card.querySelector('.tc-name') : null;
    var clubName = nameEl ? nameEl.textContent.trim() : '선택한 클럽';

    if (joinClubNum) {
      joinClubNum.value = clubNum;
    }

    if (joinClubName) {
      joinClubName.textContent = clubName;
    }

    if (joinReturnUrl) {
      joinReturnUrl.value = location.pathname + location.search;
    }

    if (joinMessage) {
      joinMessage.value = '';
    }

    updateJoinCounter();

    joinModal.classList.add('is-open');
    joinModal.setAttribute('aria-hidden', 'false');

    setTimeout(function() {
      if (joinMessage) {
        joinMessage.focus();
      }
    }, 60);
  }

  function closeJoinModal() {
    if (!joinModal) {
      return;
    }

    joinModal.classList.remove('is-open');
    joinModal.setAttribute('aria-hidden', 'true');
  }

  function updateJoinCounter() {
    if (!joinMessage || !joinCounter) {
      return;
    }

    var len = joinMessage.value.length;
    joinCounter.textContent = len + ' / 200';
    joinCounter.classList.toggle('over', len > 200);
  }

  /*
   * 가입 신청 버튼이 a.team-card 안에 있어도
   * 상세 페이지로 이동하지 않고 모달을 먼저 열도록 처리
   */
  document.addEventListener('click', function(event) {
    var joinBtn = event.target.closest('.js-open-join-modal');

    if (joinBtn) {
      event.preventDefault();
      event.stopPropagation();
      openJoinModal(joinBtn);
      return;
    }

    var closeBtn = event.target.closest('[data-join-close]');

    if (closeBtn) {
      event.preventDefault();
      event.stopPropagation();
      closeJoinModal();
    }
  }, true);

  if (joinMessage) {
    joinMessage.addEventListener('input', updateJoinCounter);
  }

  if (joinForm) {
    joinForm.addEventListener('submit', function(event) {
      var msg = joinMessage ? joinMessage.value.trim() : '';

      if (msg.length > 200) {
        alert('가입 신청 메시지는 최대 200자까지 입력할 수 있습니다.');

        if (joinMessage) {
          joinMessage.focus();
        }

        event.preventDefault();
        return;
      }

      if (joinMessage) {
        joinMessage.value = msg;
      }
    });
  }

  document.addEventListener('keydown', function(event) {
    if (event.key === 'Escape' && joinModal && joinModal.classList.contains('is-open')) {
      closeJoinModal();
    }
  });

})();
</script>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
