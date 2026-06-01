<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%--
  LDR-TEAM-02 · 클럽 정보 수정 폼 (v2 - 디자인 개선)
  URL  : /user/team/updateForm.do?club_num=...
  POST : /user/team/update.do
--%>
<c:set var="pageTitle" value="클럽 정보 수정" />
<c:set var="useSidebar" value="user" />
<c:set var="activeSide" value="club-info" />
<c:set var="pageCss"    value="club-update.css?v=3" />
<c:set var="ctx"        value="${pageContext.request.contextPath}" />

<%@ include file="/WEB-INF/views/common/header.jsp"%>

<c:set var="clubInitial" value="K" />
<c:if test="${not empty club.name}">
  <c:set var="clubInitial" value="${fn:substring(club.name, 0, 1)}" />
</c:if>

<c:set var="clubStatusLabel" value="모집중" />
<c:if test="${club.status eq 2}">
  <c:set var="clubStatusLabel" value="모집마감" />
</c:if>

<div class="cu-page">

  <section class="cu-hero">
    <div class="cu-hero-main">
      <div class="cu-eyebrow">CLUB INFO EDIT</div>

      <h1 class="cu-title">
        클럽 정보 수정
      </h1>

      <p class="cu-desc">
        클럽 소개, 활동 지역, 모집 상태, 최대 인원, 팀 로고를 수정합니다.
        팀명, 창설일, 클럽장은 별도 정책에 따라 변경할 수 없습니다.
      </p>

      <div class="cu-hero-tags">
        <span class="cu-hero-tag cu-status-tag status-${club.status}">
          <span class="cu-tag-key">상태</span>
          <strong><c:out value="${clubStatusLabel}" /></strong>
        </span>

        <span class="cu-hero-sep">/</span>

        <span class="cu-hero-tag">
          <span class="cu-tag-key">지역</span>
          <strong><c:out value="${empty club.region ? '미설정' : club.region}" /></strong>
        </span>

        <span class="cu-hero-sep">/</span>

        <span class="cu-hero-tag">
          <span class="cu-tag-key">팀원</span>
          <strong><c:out value="${memberCount}" /> / <c:out value="${club.max_number}" />명</strong>
        </span>
      </div>
    </div>

    <div class="cu-hero-card">
      <c:choose>
        <c:when test="${not empty club.photo}">
          <div class="cu-hero-logo image"
               style="background-image:url('${ctx}${club.photo}');"></div>
        </c:when>
        <c:otherwise>
          <div class="cu-hero-logo">
            <c:out value="${clubInitial}" />
          </div>
        </c:otherwise>
      </c:choose>

      <div class="cu-hero-club-name">
        <c:out value="${club.name}" />
      </div>

      <div class="cu-hero-mode">
        클럽 정보 수정 모드
      </div>
    </div>
  </section>

<c:if test="${param.updated eq '1'}">
    <div class="kt-alert kt-alert-success" style="max-width:720px;margin:0 auto 20px;">
        <span class="kt-alert-icon">✓</span>
        <div class="kt-alert-content">
            <div class="kt-alert-title">저장 완료</div>
            클럽 정보가 성공적으로 수정되었습니다.
        </div>
    </div>
</c:if>

<c:if test="${not empty errorMsg}">
    <div class="kt-alert kt-alert-danger" style="max-width:720px;margin:0 auto 20px;">
        <span class="kt-alert-icon">✕</span>
        <div class="kt-alert-content">
            <div class="kt-alert-title">수정 실패</div>
            <c:out value="${errorMsg}" />
        </div>
    </div>
</c:if>

<form class="cu-form" id="clubUpdateForm" method="post"
      action="${ctx}/user/team/update.do" enctype="multipart/form-data">
	<div class="cu-col cu-col-left">
    <input type="hidden" name="club_num"     value="${club.club_num}">
    <input type="hidden" name="region"       id="region"       value="${club.region}">
    <input type="hidden" name="currentPhoto" id="currentPhoto" value="${club.photo}">
    <input type="hidden" name="removePhoto"  id="removePhoto"  value="N">

    <%-- ══ 변경 불가 ══ --%>
    <section class="cu-panel cu-panel--locked">
        <div class="cu-panel-head">
            <div class="cu-panel-title">기본 정보</div>
            <span class="cu-lock-badge">🔒 변경 불가</span>
        </div>
        <div class="cu-panel-body">
            <div class="cu-field">
                <div class="cu-readonly-label">
                    <span class="cu-label">팀명</span>
                </div>
                <input class="cu-input cu-input--readonly" type="text"
                       value="${club.name}" readonly tabindex="-1">
                <div class="cu-help">팀명은 변경할 수 없습니다.</div>
            </div>
            <div class="cu-field">
                <div class="cu-readonly-label">
                    <span class="cu-label">창설일</span>
                </div>
                <input class="cu-input cu-input--readonly" type="text"
                       value="${club.created_at}" readonly tabindex="-1">
            </div>
        </div>
    </section>
    
        <section class="cu-panel cu-panel--guide">
	        <div class="cu-panel-head">
	            <div class="cu-panel-title">수정 안내</div>
	        </div>
	
	        <div class="cu-panel-body">
	            <ul class="cu-guide-list">
	                <li>팀명, 창설일, 클럽장은 이 화면에서 변경할 수 없습니다.</li>
	                <li>활동 지역은 시/도와 시/군/구를 선택하면 자동으로 저장됩니다.</li>
	                <li>팀 소개는 최대 500자까지 입력할 수 있습니다.</li>
	                <li>최대 인원은 현재 팀원 수보다 작게 설정할 수 없습니다.</li>
	                <li>팀 로고는 JPG, JPEG, PNG 파일만 등록할 수 있습니다.</li>
	            </ul>
	        </div>
	    </section>
	    
	    </div>
	    <div class="cu-col cu-col-right">

    <%-- ══ 수정 가능 ══ --%>
    <section class="cu-panel cu-panel--edit">
	    <div class="cu-panel-head">
	        <div class="cu-panel-title">수정 정보</div>
	    </div>
        <div class="cu-panel-body">

            <%-- 활동 지역 --%>
            <div class="cu-field">
                <label class="cu-label" for="sido">활동 지역 <span class="cu-req">*</span></label>
                <div class="cu-region-row">
                    <select class="cu-select" id="sido" name="sido" required>
                        <option value="">시/도 선택</option>
                        <option value="서울">서울특별시</option>
                        <option value="경기">경기도</option>
                        <option value="인천">인천광역시</option>
                        <option value="부산">부산광역시</option>
                        <option value="대구">대구광역시</option>
                        <option value="광주">광주광역시</option>
                        <option value="대전">대전광역시</option>
                        <option value="울산">울산광역시</option>
                        <option value="세종">세종특별자치시</option>
                        <option value="강원">강원도</option>
                        <option value="충북">충청북도</option>
                        <option value="충남">충청남도</option>
                        <option value="전북">전라북도</option>
                        <option value="전남">전라남도</option>
                        <option value="경북">경상북도</option>
                        <option value="경남">경상남도</option>
                        <option value="제주">제주특별자치도</option>
                    </select>
                    <select class="cu-select" id="sigungu" name="sigungu">
                        <option value="">시/군/구 선택</option>
                    </select>
                </div>
                <div id="regionMsg" class="cu-msg"></div>
            </div>

            <%-- 팀 소개 --%>
            <div class="cu-field">
                <label class="cu-label" for="descri">팀 소개 <span class="cu-req">*</span></label>
                <textarea class="cu-textarea" id="descri" name="descri"
                          maxlength="500" placeholder="팀 소개를 입력하세요 (최대 500자)"
                          required><c:out value="${club.descri}"/></textarea>
                <div class="cu-char-row">
                    <span class="cu-char-count" id="charCount">
                        <span class="current" id="charCurrent">0</span> / 500자
                    </span>
                </div>
            </div>

            <%-- 모집 상태 --%>
            <div class="cu-field">
                <div class="cu-label">모집 상태 <span class="cu-req">*</span></div>
                <div class="cu-status-group">
                    <label class="cu-status-card">
                        <input type="radio" name="status" value="1"
                               ${club.status != 2 ? 'checked' : ''}>
                        <div class="cu-status-card-inner">
                            <span class="cu-status-dot"></span>
                            <div class="cu-status-text">
                                <div class="cu-status-title">모집중</div>
                                <div class="cu-status-desc">신규 팀원 신청을 받습니다</div>
                            </div>
                        </div>
                    </label>
                    <label class="cu-status-card">
                        <input type="radio" name="status" value="2"
                               ${club.status == 2 ? 'checked' : ''}>
                        <div class="cu-status-card-inner">
                            <span class="cu-status-dot"></span>
                            <div class="cu-status-text">
                                <div class="cu-status-title">모집마감</div>
                                <div class="cu-status-desc">가입 신청을 받지 않습니다</div>
                            </div>
                        </div>
                    </label>
                </div>
            </div>

            <%-- 최대 인원 --%>
            <div class="cu-field">
                <label class="cu-label" for="max_number">최대 인원 <span class="cu-req">*</span></label>
                <div class="cu-number-row">
                    <select class="cu-select cu-select--narrow" id="max_number" name="max_number" required>
                        <c:forEach var="n" begin="2" end="99">
                            <option value="${n}" ${club.max_number == n ? 'selected' : ''}>${n}명</option>
                        </c:forEach>
                    </select>
                    <span class="cu-member-info">
                        현재 팀원 <strong class="cu-member-count">${memberCount}명</strong>
                    </span>
                </div>
                <div id="maxNumMsg" class="cu-msg"></div>
            </div>

        </div>
    </section>

    <%-- ══ 팀 로고 ══ --%>
    <section class="cu-panel cu-panel--logo">
	    <div class="cu-panel-head">
	        <div class="cu-panel-title">팀 로고</div>
	    </div>
        <div class="cu-panel-body">
            <div class="cu-field">
                <div class="cu-logo-wrap">
                    <div class="cu-logo-preview${not empty club.photo ? ' has-image' : ''}"
                         id="logoPreview"
                         <c:if test="${not empty club.photo}">style="background-image:url('${ctx}${club.photo}');"</c:if>>
                        <c:if test="${empty club.photo}">
                            <span class="cu-logo-initial" id="logoInitial">
                                <c:choose>
                                    <c:when test="${not empty club.name}">${club.name.charAt(0)}</c:when>
                                    <c:otherwise>?</c:otherwise>
                                </c:choose>
                            </span>
                        </c:if>
                    </div>
                    <div class="cu-logo-right">
                        <div class="cu-logo-btns">
                            <label class="cu-btn-upload" for="clubLogoFile">이미지 변경</label>
                            <input type="file" id="clubLogoFile" name="clubLogoFile"
                                   accept="image/jpeg,image/png" style="display:none;">
                            <c:if test="${not empty club.photo}">
                                <button type="button" class="cu-btn-remove" id="removeLogoBtn">로고 삭제</button>
                            </c:if>
                        </div>
                        <span class="cu-logo-filename" id="logoFilename">
                            <c:choose>
                                <c:when test="${not empty club.photo}">현재 로고 사용 중</c:when>
                                <c:otherwise>선택된 파일 없음</c:otherwise>
                            </c:choose>
                        </span>
                    </div>
                </div>
                <div class="cu-help" style="margin-top:10px;">JPG, JPEG, PNG · 최대 5MB · 권장 200×200px</div>
            </div>
        </div>
    </section>

    <div class="cu-actions">
        <a href="${ctx}/user/team/detail.do?club_num=${club.club_num}" class="cu-btn cu-btn-cancel">취소</a>
        <button type="submit" class="cu-btn cu-btn-save">저장 →</button>
    </div>
	</div>
</form>

<script>
(function () {
    var SIGUNGU = {
        '서울':['서울 강남구','서울 강동구','서울 강북구','서울 강서구','서울 관악구','서울 광진구','서울 구로구','서울 금천구','서울 노원구','서울 도봉구','서울 동대문구','서울 동작구','서울 마포구','서울 서대문구','서울 서초구','서울 성동구','서울 성북구','서울 송파구','서울 양천구','서울 영등포구','서울 용산구','서울 은평구','서울 종로구','서울 중구','서울 중랑구'],
        '경기':['경기 고양시','경기 과천시','경기 광명시','경기 광주시','경기 구리시','경기 군포시','경기 김포시','경기 남양주시','경기 동두천시','경기 부천시','경기 성남시','경기 수원시','경기 시흥시','경기 안산시','경기 안성시','경기 안양시','경기 양주시','경기 오산시','경기 용인시','경기 의왕시','경기 의정부시','경기 이천시','경기 파주시','경기 평택시','경기 하남시','경기 화성시'],
        '인천':['인천 계양구','인천 남동구','인천 동구','인천 미추홀구','인천 부평구','인천 서구','인천 연수구','인천 중구'],
        '부산':['부산 강서구','부산 금정구','부산 기장군','부산 남구','부산 동구','부산 동래구','부산 부산진구','부산 북구','부산 사상구','부산 사하구','부산 서구','부산 수영구','부산 연제구','부산 영도구','부산 중구','부산 해운대구'],
        '대구':['대구 남구','대구 달서구','대구 달성군','대구 동구','대구 북구','대구 서구','대구 수성구','대구 중구'],
        '광주':['광주 광산구','광주 남구','광주 동구','광주 북구','광주 서구'],
        '대전':['대전 대덕구','대전 동구','대전 서구','대전 유성구','대전 중구'],
        '울산':['울산 남구','울산 동구','울산 북구','울산 울주군','울산 중구'],
        '세종':['세종 세종시'],
        '강원':['강원 강릉시','강원 고성군','강원 동해시','강원 삼척시','강원 속초시','강원 양구군','강원 양양군','강원 영월군','강원 원주시','강원 인제군','강원 정선군','강원 철원군','강원 춘천시','강원 태백시','강원 평창군','강원 홍천군','강원 화천군','강원 횡성군'],
        '충북':['충북 괴산군','충북 단양군','충북 보은군','충북 영동군','충북 옥천군','충북 음성군','충북 제천시','충북 증평군','충북 진천군','충북 청주시','충북 충주시'],
        '충남':['충남 계룡시','충남 공주시','충남 금산군','충남 논산시','충남 당진시','충남 보령시','충남 부여군','충남 서산시','충남 서천군','충남 아산시','충남 예산군','충남 천안시','충남 청양군','충남 태안군','충남 홍성군'],
        '전북':['전북 고창군','전북 군산시','전북 김제시','전북 남원시','전북 무주군','전북 부안군','전북 순창군','전북 완주군','전북 익산시','전북 임실군','전북 장수군','전북 전주시','전북 정읍시','전북 진안군'],
        '전남':['전남 강진군','전남 고흥군','전남 곡성군','전남 광양시','전남 구례군','전남 나주시','전남 담양군','전남 목포시','전남 무안군','전남 보성군','전남 순천시','전남 신안군','전남 여수시','전남 영광군','전남 영암군','전남 완도군','전남 장성군','전남 장흥군','전남 진도군','전남 함평군','전남 해남군','전남 화순군'],
        '경북':['경북 경산시','경북 경주시','경북 고령군','경북 구미시','경북 군위군','경북 김천시','경북 문경시','경북 봉화군','경북 상주시','경북 성주군','경북 안동시','경북 영덕군','경북 영양군','경북 영주시','경북 영천시','경북 예천군','경북 울릉군','경북 울진군','경북 의성군','경북 청도군','경북 청송군','경북 칠곡군','경북 포항시'],
        '경남':['경남 거제시','경남 거창군','경남 고성군','경남 김해시','경남 남해군','경남 밀양시','경남 사천시','경남 산청군','경남 양산시','경남 의령군','경남 진주시','경남 창녕군','경남 창원시','경남 통영시','경남 하동군','경남 함안군','경남 함양군','경남 합천군'],
        '제주':['제주 서귀포시','제주 제주시']
    };

    document.addEventListener('DOMContentLoaded', function () {

        /* ── 지역 복원 ── */
        var sidoEl    = document.getElementById('sido');
        var sigunguEl = document.getElementById('sigungu');
        var regionEl  = document.getElementById('region');

        function fillSigungu(key, selected) {
            sigunguEl.innerHTML = '<option value="">시/군/구 선택</option>';
            (SIGUNGU[key] || []).forEach(function(v) {
                var o = document.createElement('option');
                o.value = v; o.textContent = v;
                if (v === selected) o.selected = true;
                sigunguEl.appendChild(o);
            });
        }

        function syncRegion() {
            regionEl.value = sigunguEl.value || sidoEl.value || '';
        }

        var saved = (regionEl.value || '').trim();
        if (saved) {
            var key = saved.split(' ')[0];
            for (var i = 0; i < sidoEl.options.length; i++) {
                if (sidoEl.options[i].value === key) { sidoEl.options[i].selected = true; break; }
            }
            fillSigungu(key, saved);
        }

        sidoEl.addEventListener('change', function() { fillSigungu(sidoEl.value, ''); syncRegion(); });
        sigunguEl.addEventListener('change', syncRegion);

        /* ── 글자수 ── */
        var descriEl = document.getElementById('descri');
        var curEl    = document.getElementById('charCurrent');
        var cntWrap  = document.getElementById('charCount');
        function updateCount() {
            var l = descriEl.value.length;
            curEl.textContent = l;
            cntWrap.classList.toggle('over', l > 500);
        }
        descriEl.addEventListener('input', updateCount);
        updateCount();

        /* ── 최대 인원 경고 ── */
        var mc       = parseInt('${memberCount}', 10) || 0;
        var maxEl    = document.getElementById('max_number');
        var maxMsg   = document.getElementById('maxNumMsg');
        function checkMax() {
            var v = parseInt(maxEl.value, 10);
            maxMsg.textContent = v < mc ? '현재 팀원(' + mc + '명)보다 작을 수 없습니다.' : '';
            maxMsg.className = 'cu-msg' + (v < mc ? ' cu-msg--err' : '');
        }
        maxEl.addEventListener('change', checkMax);
        checkMax();

        /* ── 로고 미리보기 ── */
        var fileInput  = document.getElementById('clubLogoFile');
        var preview    = document.getElementById('logoPreview');
        var filenameEl = document.getElementById('logoFilename');
        var removeIn   = document.getElementById('removePhoto');
        var removeBtn  = document.getElementById('removeLogoBtn');

        if (fileInput) {
            fileInput.addEventListener('change', function() {
                var f = fileInput.files[0];
                if (!f) return;
                if (f.size > 5*1024*1024) { alert('5MB 이하 파일만 업로드 가능합니다.'); fileInput.value=''; return; }
                var ext = f.name.split('.').pop().toLowerCase();
                if (['jpg','jpeg','png'].indexOf(ext) < 0) { alert('JPG, JPEG, PNG만 가능합니다.'); fileInput.value=''; return; }
                removeIn.value = 'N';
                filenameEl.textContent = f.name;
                var r = new FileReader();
                r.onload = function(e) {
                    preview.style.cssText = 'background-image:url("'+e.target.result+'");background-size:cover;background-position:center;';
                    preview.classList.add('has-image');
                    var ini = preview.querySelector('.cu-logo-initial');
                    if (ini) ini.remove();
                };
                r.readAsDataURL(f);
            });
        }

        if (removeBtn) {
            removeBtn.addEventListener('click', function() {
                if (!confirm('현재 로고를 삭제하시겠습니까?')) return;
                removeIn.value = 'Y';
                document.getElementById('currentPhoto').value = '';
                preview.style.backgroundImage = '';
                preview.classList.remove('has-image');
                if (!preview.querySelector('.cu-logo-initial')) {
                    var s = document.createElement('span');
                    s.className='cu-logo-initial'; s.id='logoInitial';
                    s.textContent='${not empty club.name ? club.name.substring(0,1) : "?"}';
                    preview.appendChild(s);
                }
                filenameEl.textContent = '선택된 파일 없음';
                if (fileInput) fileInput.value = '';
                removeBtn.style.display = 'none';
            });
        }

        /* ── 폼 제출 전 검사 ── */
        document.getElementById('clubUpdateForm').addEventListener('submit', function(e) {
            syncRegion();
            var regMsg = document.getElementById('regionMsg');
            if (!regionEl.value) {
                e.preventDefault();
                regMsg.textContent='활동 지역을 선택하세요.'; regMsg.className='cu-msg cu-msg--err';
                sidoEl.focus(); return;
            }
            regMsg.textContent=''; regMsg.className='cu-msg';
            var len = descriEl.value.trim().length;
            if (len === 0 || len > 500) { e.preventDefault(); descriEl.focus(); return; }
            if (parseInt(maxEl.value,10) < mc) { e.preventDefault(); maxEl.focus(); return; }
        });
    });
})();
</script>
</div>
<%@ include file="/WEB-INF/views/common/footer.jsp"%>
