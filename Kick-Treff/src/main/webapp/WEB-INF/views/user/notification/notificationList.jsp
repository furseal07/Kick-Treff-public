<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%--
  ════════════════════════════════════════════════════════════════
   USER-NOTIFICATION-LIST · user/notification/list.jsp
   사용자 전체 알림 목록
   URL: /user/notification/list.do

   대시보드 내부 페이지 전용:
   - header_dashboard.jsp 사용
   - 사용자 사이드바 유지
   - footer include 하지 않음
   - 본문은 히어로 + 요약 + 필터/목록 + 하단 안내 카드 구조
  ════════════════════════════════════════════════════════════════
--%>
<c:set var="pageTitle"  value="내 알림" />
<c:set var="useSidebar" value="user" />
<c:set var="hasSidebar" value="true" />
<c:set var="activeSide" value="notifications" />
<c:set var="pageCss"    value="notification-list.css" />
<c:set var="ctx"        value="${pageContext.request.contextPath}" />

<c:set var="pRead"    value="${param.read}" />
<c:set var="pType"    value="${param.type}" />
<c:set var="pSort"    value="${empty param.sort ? 'latest' : param.sort}" />
<c:set var="pKeyword" value="${param.keyword}" />


<%@ include file="/WEB-INF/views/common/header.jsp" %>
<script src="${pageContext.request.contextPath}/js/jquery-3.7.1.min.js"></script>
<script>
$(function(){

	$(document).on('click', '#readAllBtn', function(e){

		// a 태그 이동 막기
		e.preventDefault();

		$.ajax({
			url:$(this).attr('href'),
			type:'post',
			dataType:'json',
			success:function(param){

				if(param.result == 'logout'){
					alert('로그인 후 사용하세요');
					location.href='${ctx}/users/loginUserForm.do';
				}
				else if(param.result == 'success'){

					// unread 숫자
					$('.nt-unread-num').text('0');

					// unread 처리 제거
					$('.nt-item.unread').each(function(){

						$(this)
							.removeClass('unread')
							.addClass('read');

						// new dot 제거
						$(this).find('.nt-new-dot').remove();

						// badge 변경
						$(this)
							.find('.nt-badge.lime')
							.removeClass('lime')
							.text('READ');
					});

					alert('모든 알림을 읽음 처리했습니다.');
					location.reload();
				}
				else{
					alert('처리 실패');
				}
			},
			error:function(){
				alert('네트워크 오류');
			}
		});

	});

});

</script>
<div class="nt-page nt-page-dashboard">

  <%-- 상단 히어로 --%>
  <section class="nt-hero">
    <div class="nt-hero-left">
      <div class="nt-eyebrow">USR · NOTIFICATION</div>
      <h1 class="nt-title">NOTIFICATION <span>CENTER</span></h1>
      <p class="nt-desc">
        매치 확정, 클럽 가입, 공지사항, 포인트 등 KICK-TREFF 활동 알림을 한곳에서 확인하세요.
      </p>
    </div>

    <div class="nt-hero-right">
      <div class="nt-bell">🔔</div>
      <div class="nt-unread-num">
        <c:out value="${empty unreadCount ? 0 : unreadCount}" />
      </div>
      <div class="nt-unread-label">UNREAD</div>
    </div>
  </section>

  <%-- 요약 카드 --%>
  <div class="nt-summary-grid">
    <a class="nt-summary-card ${empty pRead and empty pType ? 'on' : ''}"
       href="${ctx}/user/notification/list.do">
      <div class="nt-sum-label">TOTAL</div>
      <div class="nt-sum-value"><c:out value="${empty totalCount ? 0 : totalCount}" /></div>
      <div class="nt-sum-desc">전체 알림</div>
    </a>

    <a class="nt-summary-card ${pRead eq 'unread' ? 'on' : ''}"
       href="${ctx}/user/notification/list.do?read=unread">
      <div class="nt-sum-label">UNREAD</div>
      <div class="nt-sum-value lime"><c:out value="${empty unreadCount ? 0 : unreadCount}" /></div>
      <div class="nt-sum-desc">읽지 않은 알림</div>
    </a>

    <a class="nt-summary-card ${pType eq 'match' ? 'on' : ''}"
       href="${ctx}/user/notification/list.do?type=match">
      <div class="nt-sum-label">MATCH</div>
      <div class="nt-sum-value"><c:out value="${empty matchCount ? 0 : matchCount}" /></div>
      <div class="nt-sum-desc">매치 알림</div>
    </a>

    <a class="nt-summary-card ${pType eq 'club' ? 'on' : ''}"
       href="${ctx}/user/notification/list.do?type=club">
      <div class="nt-sum-label">CLUB</div>
      <div class="nt-sum-value"><c:out value="${empty clubCount ? 0 : clubCount}" /></div>
      <div class="nt-sum-desc">클럽 알림</div>
    </a>
  </div>

  <%-- 필터 + 목록 --%>
  <div class="nt-layout">

    <%-- 좌측 필터 --%>
    <aside class="nt-filter">
      <div class="nt-filter-title">FILTER</div>

      <div class="nt-filter-group">
        <div class="nt-filter-label">읽음 상태</div>
        <button type="button" class="nt-filter-btn ${empty pRead ? 'on' : ''}"
                onclick="setFilter('read','')">전체</button>
        <button type="button" class="nt-filter-btn ${pRead eq 'unread' ? 'on' : ''}"
                onclick="setFilter('read','unread')">안 읽음</button>
        <button type="button" class="nt-filter-btn ${pRead eq 'read' ? 'on' : ''}"
                onclick="setFilter('read','read')">읽음</button>
      </div>

      <div class="nt-filter-group">
        <div class="nt-filter-label">알림 유형</div>
        <button type="button" class="nt-type-btn ${empty pType ? 'on' : ''}"
                onclick="setFilter('type','')">전체</button>
        <button type="button" class="nt-type-btn ${pType eq 'club' ? 'on' : ''}"
                onclick="setFilter('type','club')">클럽</button>
        <button type="button" class="nt-type-btn ${pType eq 'match' ? 'on' : ''}"
                onclick="setFilter('type','match')">매치</button>
        <button type="button" class="nt-type-btn ${pType eq 'notice' ? 'on' : ''}"
                onclick="setFilter('type','notice')">공지</button>
        <button type="button" class="nt-type-btn ${pType eq 'point' ? 'on' : ''}"
                onclick="setFilter('type','point')">포인트</button>
      </div>

      <div class="nt-filter-group">
        <div class="nt-filter-label">정렬</div>
        <button type="button" class="nt-sort-btn ${pSort eq 'latest' ? 'on' : ''}"
                onclick="setFilter('sort','latest')">최신순</button>
        <button type="button" class="nt-sort-btn ${pSort eq 'oldest' ? 'on' : ''}"
                onclick="setFilter('sort','oldest')">오래된순</button>
      </div>

      <button type="button" class="nt-reset-btn" onclick="resetFilters()">
        ↺ 필터 초기화
      </button>
    </aside>

    <%-- 우측 메인 목록 --%>
    <main class="nt-main">

      <form class="nt-search" method="get" action="${ctx}/user/notification/list.do">
        <input type="hidden" name="read" value="${pRead}" />
        <input type="hidden" name="type" value="${pType}" />
        <input type="hidden" name="sort" value="${pSort}" />
        <input type="hidden" name="page" value="1" />

        <input class="nt-search-input"
               type="text"
               name="keyword"
               value="${pKeyword}"
               placeholder="알림 제목 또는 내용을 검색하세요">

        <button class="nt-search-btn" type="submit">🔍 검색</button>
      </form>

      <div class="nt-applied-filter">
        <span class="nt-af-label">적용된 필터</span>

        <c:if test="${not empty pRead}">
          <button type="button" class="nt-af-tag" onclick="setFilter('read','')">
            <c:choose>
              <c:when test="${pRead eq 'unread'}">안 읽음</c:when>
              <c:when test="${pRead eq 'read'}">읽음</c:when>
              <c:otherwise><c:out value="${pRead}" /></c:otherwise>
            </c:choose>
            <span>✕</span>
          </button>
        </c:if>

        <c:if test="${not empty pType}">
          <button type="button" class="nt-af-tag" onclick="setFilter('type','')">
            <c:choose>
              <c:when test="${pType eq 'club'}">클럽</c:when>
              <c:when test="${pType eq 'match'}">매치</c:when>
              <c:when test="${pType eq 'notice'}">공지</c:when>
              <c:when test="${pType eq 'point'}">포인트</c:when>
              <c:otherwise><c:out value="${pType}" /></c:otherwise>
            </c:choose>
            <span>✕</span>
          </button>
        </c:if>

        <c:if test="${not empty pKeyword}">
          <button type="button" class="nt-af-tag" onclick="location.href='${ctx}/user/notification/list.do'">
            검색어: <c:out value="${pKeyword}" /> <span>✕</span>
          </button>
        </c:if>
      </div>

      <section class="nt-list-panel">
        <div class="nt-panel-head">
          <div>
            <h2 class="nt-panel-title">알림 목록</h2>
            <p class="nt-panel-desc">최근 활동 알림을 최신순으로 확인할 수 있습니다.</p>
          </div>

          <c:if test="${not empty notifications}">
            <a class="nt-read-all" id="readAllBtn" href="${ctx}/user/notification/readAll.do">
              모두 읽음 처리
            </a>
          </c:if>
        </div>

        <c:choose>
          <c:when test="${empty notifications}">
            <div class="nt-empty">
              <div class="nt-empty-icon">🔕</div>
              <div class="nt-empty-title">표시할 알림이 없습니다</div>
              <div class="nt-empty-desc">
                매치 확정, 클럽 가입, 공지사항 등 새로운 알림이 생기면 이곳에 표시됩니다.
              </div>
            </div>
          </c:when>

          <c:otherwise>
            <div class="nt-list">
           <c:forEach var="n" items="${notifications}">
  <a class="nt-item ${n.is_read == 0 ? 'unread' : 'read'}"
     href="${ctx}/user/notification/read.do?notification_num=${n.notification_num}">

    <!-- 아이콘 -->
    <div class="nt-item-icon">
      <c:choose>
        <c:when test="${n.notification_type eq 1}">👥</c:when>
        <c:when test="${n.notification_type eq 2}">⚽</c:when>
        <c:when test="${n.notification_type eq 3}">📢</c:when>
        <c:when test="${n.notification_type eq 4}">🪙</c:when>
        <c:when test="${n.notification_type eq 5}">📩</c:when>
        <c:otherwise>🔔</c:otherwise>
      </c:choose>
    </div>

    <div class="nt-item-body">

      <div class="nt-item-top">
        <div class="nt-item-title">
          <c:if test="${n.is_read == 0}">
            <span class="nt-new-dot"></span>
          </c:if>

          <c:out value="${n.title}" />
        </div>

        <div class="nt-item-time">
          <fmt:formatDate value="${n.created_at}" pattern="MM/dd HH:mm" />
        </div>
      </div>

      <div class="nt-item-content">
        <c:out value="${n.content}" />
      </div>

      <div class="nt-item-meta">

        <!-- read 상태 -->
        <span class="nt-badge ${n.is_read == 0 ? 'lime' : ''}">
          <c:choose>
            <c:when test="${n.is_read == 0}">UNREAD</c:when>
            <c:otherwise>READ</c:otherwise>
          </c:choose>
        </span>

        <!-- type -->
        <span class="nt-badge">
          <c:choose>
            <c:when test="${n.notification_type eq 1}">CLUB</c:when>
            <c:when test="${n.notification_type eq 2}">MATCH</c:when>
            <c:when test="${n.notification_type eq 3}">NOTICE</c:when>
            <c:when test="${n.notification_type eq 4}">POINT</c:when>
            <c:when test="${n.notification_type eq 5}">CHAT</c:when>
            <c:otherwise>SYSTEM</c:otherwise>
          </c:choose>
        </span>

      </div>

    </div>
  </a>
</c:forEach>
            </div>
          </c:otherwise>
        </c:choose>
      </section>

      <c:if test="${totalPages > 1}">
        <div class="nt-pager">
          <c:choose>
            <c:when test="${currentPage <= 1}">
              <span class="nt-page-btn disabled">‹</span>
            </c:when>
            <c:otherwise>
              <a class="nt-page-btn" href="${ctx}/user/notification/list.do?${filterQuery}&page=${currentPage - 1}">‹</a>
            </c:otherwise>
          </c:choose>

          <c:forEach var="i" begin="${startPage}" end="${endPage}">
            <a class="nt-page-btn ${i eq currentPage ? 'on' : ''}"
               href="${ctx}/user/notification/list.do?${filterQuery}&page=${i}">${i}</a>
          </c:forEach>

          <c:choose>
            <c:when test="${currentPage >= totalPages}">
              <span class="nt-page-btn disabled">›</span>
            </c:when>
            <c:otherwise>
              <a class="nt-page-btn" href="${ctx}/user/notification/list.do?${filterQuery}&page=${currentPage + 1}">›</a>
            </c:otherwise>
          </c:choose>
        </div>
      </c:if>
    </main>
  </div>

  <%-- 하단 안내 카드 --%>
  <div class="nt-bottom-panels">
    <section class="nt-side-card nt-guide-card">
      <div class="nt-side-title">알림 안내</div>
      <p>
        읽지 않은 알림은 라임색 점으로 표시됩니다. 중요한 매치·클럽 알림은 확인 후 읽음 처리하세요.
      </p>
    </section>

    <section class="nt-side-card">
      <div class="nt-side-title">빠른 이동</div>
      <div class="nt-quick-list">
        <a href="${ctx}/user/dashboard.do">대시보드 <span>→</span></a>
        <a href="${ctx}/user/team/list.do">클럽 찾기 <span>→</span></a>
        <a href="${ctx}/com/match/list.do">매치 찾기 <span>→</span></a>
        <a href="${ctx}/cs/myInquiryList.do">내 문의내역 <span>→</span></a>
      </div>
    </section>

    <section class="nt-side-card">
      <div class="nt-side-title">읽음 기준</div>
      <ul class="nt-rule-list">
        <li>알림 상세를 확인하면 읽음 처리할 수 있습니다.</li>
        <li>필터로 안 읽은 알림만 모아볼 수 있습니다.</li>
        <li>오래된 알림은 정책에 따라 자동 정리될 수 있습니다.</li>
      </ul>
    </section>
  </div>
</div>

<script>
(function() {
  function getParams() {
    var params = {};
    var query = location.search.replace(/^\?/, '');

    if (!query) {
      return params;
    }

    query.split('&').forEach(function(item) {
      if (!item) return;

      var idx = item.indexOf('=');
      var key;
      var value;

      if (idx < 0) {
        key = decodeURIComponent(item);
        value = '';
      } else {
        key = decodeURIComponent(item.substring(0, idx));
        value = decodeURIComponent(item.substring(idx + 1));
      }

      params[key] = value;
    });

    return params;
  }

  window.setFilter = function(key, value) {
    var params = getParams();

    if (value === '' || value === null || value === undefined) {
      delete params[key];
    } else {
      params[key] = value;
    }

    params.page = '1';

    var qs = Object.keys(params).map(function(k) {
      return encodeURIComponent(k) + '=' + encodeURIComponent(params[k]);
    }).join('&');

    location.href = '${ctx}/user/notification/list.do' + (qs ? '?' + qs : '');
  };

  window.resetFilters = function() {
    location.href = '${ctx}/user/notification/list.do';
  };
})();
</script>
<%@ include file="/WEB-INF/views/common/footer.jsp" %>