<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%--
  ════════════════════════════════════════════════════════════════
   USR-TEAM-CREATE · createForm.jsp
   클럽 생성 폼 (URL: /usr/team/createForm.do, GET)

   필드 (DB clubs 테이블 기준):
     - name       : 클럽명 *
     - region     : 활동 지역 *
     - descri     : 클럽 소개 *
     - max_number : 인원 제한 *
     - photo      : 로고 경로 (텍스트)

   ※ 깡통 단계: 폼만 보여주기. action 속성은 일단 미연결.
  ════════════════════════════════════════════════════════════════
--%>
<c:set var="pageTitle" value="클럽 생성" />
<c:set var="useSidebar" value="user" />
<c:set var="activeSide" value="club-create" />
<c:set var="pageCss" value="club-create.css?v=4" />
<c:set var="ctx" value="${pageContext.request.contextPath}" />

<%@ include file="/WEB-INF/views/common/header_dashboard.jsp"%>

<div class="club-create-layout">
  <div class="club-create-main">



<%-- 페이지 헤더 --%>
<div class="pg-header">
	<div class="pg-eyebrow">TEAM · CREATE</div>
	<h1 class="pg-title">
		클럽 생성
	</h1>
	<p class="pg-desc">좋은 팀명과 매력적인 소개로 새로운 클럽을 만들어 보세요.</p>
</div>

<%-- 폼 --%>
<c:if test="${not empty errorMsg}">
	<div class="kt-alert kt-alert-danger">
		<span class="kt-alert-icon">✕</span>
		<div class="kt-alert-content">
			<div class="kt-alert-title">클럽 생성 실패</div>
			<c:out value="${errorMsg}" />
		</div>
	</div>
</c:if>

<c:if test="${param.created eq '1'}">
	<div class="kt-alert kt-alert-success">
		<span class="kt-alert-icon">✓</span>
		<div class="kt-alert-content">
			<div class="kt-alert-title">클럽 생성 완료</div>
			클럽이 정상적으로 생성되었습니다.
		</div>
	</div>
</c:if>
<form class="cc-form"
      id="clubCreateForm"
      method="post"
      action="${ctx}/user/team/create.do"
      enctype="multipart/form-data">

	<%-- ══ 기본 정보 ══ --%>
	<section class="cc-panel">
		<div class="cc-panel-head">
			<div class="cc-panel-title">기본 정보</div>
		</div>
		<div class="cc-panel-body">

			<div class="cc-field">
				<label class="cc-label" for="name"> 클럽명 <span class="cc-req">*</span>
				</label>

				<div class="cc-name-row">
					<input class="cc-input" type="text" id="name" name="name"
						placeholder="클럽명을 입력하세요" maxlength="50" value="${club.name}"
						autocomplete="off" required>

					<button type="button" class="cc-btn cc-btn-check"
						id="clubNameCheckBtn">중복확인</button>
				</div>

				<div id="clubNameMsg" class="cc-msg">클럽명 중복확인을 해주세요.</div>

				<div class="cc-help">2~50자 이내, 한글/영문/숫자/공백/-/_ 사용 가능</div>
			</div>

			<div class="cc-field">
			  <label class="cc-label">
			    활동 지역 <span class="cc-req">*</span>
			  </label>
			
			  <div class="cc-region-row">
			    <select class="cc-select"
			            id="sido"
			            name="sido"
			            required>
			      <option value="">시/도 선택</option>
			      <option value="서울특별시">서울특별시</option>
			      <option value="경기도">경기도</option>
			      <option value="인천광역시">인천광역시</option>
			      <option value="부산광역시">부산광역시</option>
			      <option value="대구광역시">대구광역시</option>
			      <option value="광주광역시">광주광역시</option>
			      <option value="대전광역시">대전광역시</option>
			      <option value="울산광역시">울산광역시</option>
			      <option value="세종특별자치시">세종특별자치시</option>
			      <option value="강원도">강원도</option>
			      <option value="충청북도">충청북도</option>
			      <option value="충청남도">충청남도</option>
			      <option value="전라북도">전라북도</option>
			      <option value="전라남도">전라남도</option>
			      <option value="경상북도">경상북도</option>
			      <option value="경상남도">경상남도</option>
			      <option value="제주특별자치도">제주특별자치도</option>
			    </select>
			
			    <select class="cc-select"
			            id="sigungu"
			            name="sigungu"
			            required>
			      <option value="">시/구/군 선택</option>
			    </select>
			  </div>
			
			  <%-- 기존 ClubCreateAction 호환용. JS에서 "시도 시군구"로 채움 --%>
			  <input type="hidden"
			         id="region"
			         name="region"
			         value="${club.region}">
			
			  <div class="cc-help">
			    주로 활동하는 지역을 선택해주세요. 예: 서울특별시 강남구
			  </div>
			</div>

			<div class="cc-field">
				<label class="cc-label" for="descri"> 클럽 소개 <span
					class="cc-req">*</span>
				</label>
				<textarea class="cc-textarea" id="descri" name="descri"
					placeholder="클럽에 대해 자유롭게 소개해주세요.&#10;팀 분위기, 목표, 활동 방식 등을 작성하면 좋아요!"
					maxlength="4000" rows="6" required></textarea>
				<div class="cc-help">
				  <span id="descriCounter">0 / 4000자</span>
				</div>
			</div>

			<div class="cc-field">
			  <label class="cc-label" for="max_number">
			    인원 제한 <span class="cc-req">*</span>
			  </label>
			
			  <select class="cc-select"
			          id="max_number"
			          name="max_number"
			          required>
			    <option value=""
			            ${empty club or club.maxNumber == 0 ? 'selected' : ''}
			            disabled
			            hidden>
			      인원 선택
			    </option>
			
			    <option value="10" ${club.maxNumber == 10 ? 'selected' : ''}>10명</option>
			    <option value="15" ${club.maxNumber == 15 ? 'selected' : ''}>15명</option>
			    <option value="20" ${club.maxNumber == 20 ? 'selected' : ''}>20명</option>
			    <option value="25" ${club.maxNumber == 25 ? 'selected' : ''}>25명</option>
			    <option value="30" ${club.maxNumber == 30 ? 'selected' : ''}>30명</option>
			    <option value="40" ${club.maxNumber == 40 ? 'selected' : ''}>40명</option>
			    <option value="50" ${club.maxNumber == 50 ? 'selected' : ''}>50명</option>
			  </select>
			
			  <div class="cc-help">
			    클럽에서 받을 최대 인원을 선택해주세요.
			  </div>
			</div>

		</div>
	</section>

	<%-- ══ 클럽 로고 ══ --%>
	<section class="cc-panel">
		<div class="cc-panel-head">
			<div class="cc-panel-title">클럽 로고</div>
		</div>
		<div class="cc-panel-body">

			<div class="cc-field">
			  <label class="cc-label">
			    클럽 로고 <span class="cc-optional">선택</span>
			  </label>
			
			  <div class="cc-logo-uploader">
			
			    <div class="cc-logo-preview" id="clubLogoPreview">
			      <span class="cc-logo-initial">CLUB</span>
			    </div>
			
			    <div class="cc-logo-controls">
			      <div class="cc-logo-title">
			        클럽 대표 이미지를 등록하세요.
			      </div>
			
			      <div class="cc-logo-desc">
			        JPG, JPEG, PNG 파일만 업로드할 수 있습니다. 최대 5MB까지 가능합니다.
			      </div>
			
			      <div class="cc-logo-actions">
			        <button type="button"
			                class="cc-logo-btn"
			                id="clubLogoChangeBtn">
			          변경
			        </button>
			
			        <button type="button"
			                class="cc-logo-btn ghost"
			                id="clubLogoResetBtn">
			          기본 로고 사용
			        </button>
			      </div>
			
			      <div class="cc-file-name" id="clubLogoFileName">
			        선택된 파일 없음
			      </div>
			    </div>
			  </div>
			
			  <input type="file"
			         id="clubLogoFile"
			         name="clubLogoFile"
			         accept=".jpg,.jpeg,.png,image/jpeg,image/png"
			         style="display:none;">
			
			  <input type="hidden"
			         id="useDefaultLogo"
			         name="useDefaultLogo"
			         value="N">
			
			  <div class="cc-help">
			    저장 시 서버에 업로드되고, DB에는 이미지 경로만 저장됩니다.
			  </div>
			</div>

		</div>
	</section>

	<%-- 액션 버튼 --%>
	<div class="cc-actions">
		<button type="button" class="cc-btn cc-btn-cancel"
			onclick="location.href='${ctx}/com/team/list.do'">취소</button>
		<button type="submit" class="cc-btn cc-btn-submit">
			클럽 생성 <span class="arrow">→</span>
		</button>
	</div>

</form>

<%-- 안내 문구 --%>
<div class="cc-notice">
  <div class="cc-notice-title">💡 클럽 생성 안내</div>
  <ul class="cc-notice-list">
    <li>클럽을 생성하면 자동으로 <strong>클럽장(LDR)</strong> 권한이 부여됩니다.</li>
    <li>1인 1팀 정책이 적용되어 있어 이미 다른 클럽에 소속된 경우 새 클럽을 만들 수 없습니다.</li>
    <li>클럽명은 다른 클럽과 중복될 수 없습니다.</li>
  </ul>
</div>

  </div><%-- /.club-create-main --%>

  <aside class="cc-progress-side" aria-label="클럽 생성 진행도">
    <div class="cc-progress-card">

      <div class="ccp-eyebrow">클럽 생성</div>

      <h2 class="ccp-title">
        생성<br>
        <span>진행도</span>
      </h2>

      <p class="ccp-desc">
        필수 정보를 모두 입력하면 클럽 생성이 가능합니다.
        현재 완료 상태를 확인하면서 작성하세요.
      </p>

      <div class="ccp-meter">
        <div class="ccp-meter-top">
          <span>REQUIRED PROGRESS</span>
          <strong id="clubCreateProgressPct">0%</strong>
        </div>

        <div class="ccp-bar">
          <div class="ccp-fill" id="clubCreateProgressFill"></div>
        </div>

        <div class="ccp-status" id="clubCreateProgressStatus">
          클럽명 중복확인부터 시작하세요.
        </div>
      </div>

      <div class="ccp-index" id="clubCreateProgressIndex">

        <button type="button"
                class="ccpi-item"
                data-cc-progress="name"
                data-focus-target="name">
          <span class="ccpi-num">01</span>
          <span class="ccpi-name">클럽명 중복확인</span>
          <span class="ccpi-tag required">필수</span>
        </button>

        <button type="button"
                class="ccpi-item"
                data-cc-progress="region"
                data-focus-target="sido">
          <span class="ccpi-num">02</span>
          <span class="ccpi-name">활동 지역</span>
          <span class="ccpi-tag required">필수</span>
        </button>

        <button type="button"
                class="ccpi-item"
                data-cc-progress="descri"
                data-focus-target="descri">
          <span class="ccpi-num">03</span>
          <span class="ccpi-name">클럽 소개</span>
          <span class="ccpi-tag required">필수</span>
        </button>

        <button type="button"
                class="ccpi-item"
                data-cc-progress="max_number"
                data-focus-target="max_number">
          <span class="ccpi-num">04</span>
          <span class="ccpi-name">인원 제한</span>
          <span class="ccpi-tag required">필수</span>
        </button>

        <button type="button"
                class="ccpi-item"
                data-cc-progress="logo"
                data-focus-target="clubLogoChangeBtn">
          <span class="ccpi-num">05</span>
          <span class="ccpi-name">클럽 로고</span>
          <span class="ccpi-tag optional">선택</span>
        </button>

      </div>

      <div class="ccp-bottom">
        <strong>TIP</strong>
        좋은 클럽명과 구체적인 소개는 가입 신청률을 높입니다.
      </div>

    </div>
  </aside>

</div><%-- /.club-create-layout --%>

<script>
(function() {
  document.addEventListener('DOMContentLoaded', function() {

    /* ─────────────────────────────
       지역 선택
       ───────────────────────────── */

    const regionMap = {
      '서울특별시': [
        '강남구','강동구','강북구','강서구','관악구','광진구','구로구','금천구',
        '노원구','도봉구','동대문구','동작구','마포구','서대문구','서초구','성동구',
        '성북구','송파구','양천구','영등포구','용산구','은평구','종로구','중구','중랑구'
      ],
      '경기도': [
        '수원시','성남시','고양시','용인시','부천시','안산시','안양시','남양주시',
        '화성시','평택시','의정부시','시흥시','파주시','김포시','광명시','광주시',
        '군포시','오산시','이천시','안성시','의왕시','하남시','여주시','양주시',
        '구리시','포천시','동두천시','과천시','양평군','가평군','연천군'
      ],
      '인천광역시': [
        '중구','동구','미추홀구','연수구','남동구','부평구','계양구','서구','강화군','옹진군'
      ],
      '부산광역시': [
        '중구','서구','동구','영도구','부산진구','동래구','남구','북구','해운대구',
        '사하구','금정구','강서구','연제구','수영구','사상구','기장군'
      ],
      '대구광역시': [
        '중구','동구','서구','남구','북구','수성구','달서구','달성군','군위군'
      ],
      '광주광역시': [
        '동구','서구','남구','북구','광산구'
      ],
      '대전광역시': [
        '동구','중구','서구','유성구','대덕구'
      ],
      '울산광역시': [
        '중구','남구','동구','북구','울주군'
      ],
      '세종특별자치시': [
        '세종시'
      ],
      '강원도': [
        '춘천시','원주시','강릉시','동해시','태백시','속초시','삼척시',
        '홍천군','횡성군','영월군','평창군','정선군','철원군','화천군',
        '양구군','인제군','고성군','양양군'
      ],
      '충청북도': [
        '청주시','충주시','제천시','보은군','옥천군','영동군','증평군',
        '진천군','괴산군','음성군','단양군'
      ],
      '충청남도': [
        '천안시','공주시','보령시','아산시','서산시','논산시','계룡시','당진시',
        '금산군','부여군','서천군','청양군','홍성군','예산군','태안군'
      ],
      '전라북도': [
        '전주시','군산시','익산시','정읍시','남원시','김제시','완주군','진안군',
        '무주군','장수군','임실군','순창군','고창군','부안군'
      ],
      '전라남도': [
        '목포시','여수시','순천시','나주시','광양시','담양군','곡성군','구례군',
        '고흥군','보성군','화순군','장흥군','강진군','해남군','영암군','무안군',
        '함평군','영광군','장성군','완도군','진도군','신안군'
      ],
      '경상북도': [
        '포항시','경주시','김천시','안동시','구미시','영주시','영천시','상주시',
        '문경시','경산시','의성군','청송군','영양군','영덕군','청도군','고령군',
        '성주군','칠곡군','예천군','봉화군','울진군','울릉군'
      ],
      '경상남도': [
        '창원시','진주시','통영시','사천시','김해시','밀양시','거제시','양산시',
        '의령군','함안군','창녕군','고성군','남해군','하동군','산청군','함양군',
        '거창군','합천군'
      ],
      '제주특별자치도': [
        '제주시','서귀포시'
      ]
    };

    const sido = document.getElementById('sido');
    const sigungu = document.getElementById('sigungu');
    const region = document.getElementById('region');

    function renderSigungu(selectedSido, selectedSigungu) {
      sigungu.innerHTML = '<option value="">시/구/군 선택</option>';

      if (!selectedSido || !regionMap[selectedSido]) {
        syncRegion();
        return;
      }

      regionMap[selectedSido].forEach(function(item) {
        const option = document.createElement('option');
        option.value = item;
        option.textContent = item;

        if (item === selectedSigungu) {
          option.selected = true;
        }

        sigungu.appendChild(option);
      });

      syncRegion();
    }

    function syncRegion() {
      if (sido.value && sigungu.value) {
        region.value = sido.value + ' ' + sigungu.value;
      } else {
        region.value = '';
      }
    }

    sido.addEventListener('change', function() {
      renderSigungu(sido.value, '');
    });

    sigungu.addEventListener('change', function() {
      syncRegion();
    });

    /* validation 실패 후 돌아온 경우 기존 region 값 복원 */
    if (region.value) {
      const saved = region.value.trim();
      const firstSpace = saved.indexOf(' ');

      if (firstSpace > -1) {
        const savedSido = saved.substring(0, firstSpace);
        const savedSigungu = saved.substring(firstSpace + 1);

        if (regionMap[savedSido]) {
          sido.value = savedSido;
          renderSigungu(savedSido, savedSigungu);
        }
      }
    }

    /* ─────────────────────────────
       클럽 로고 업로드 미리보기
       ───────────────────────────── */

    const changeBtn = document.getElementById('clubLogoChangeBtn');
    const resetBtn = document.getElementById('clubLogoResetBtn');
    const fileInput = document.getElementById('clubLogoFile');
    const useDefaultLogo = document.getElementById('useDefaultLogo');
    const preview = document.getElementById('clubLogoPreview');
    const fileName = document.getElementById('clubLogoFileName');

    if (changeBtn && resetBtn && fileInput && preview && fileName && useDefaultLogo) {

    	  function ensureLogoText() {
    	    if (!preview.querySelector('.cc-logo-initial')) {
    	      const span = document.createElement('span');
    	      span.className = 'cc-logo-initial';
    	      span.textContent = 'CLUB';
    	      preview.appendChild(span);
    	    }
    	  }

    	  function clearLogoPreview(labelText) {
    	    fileInput.value = '';
    	    useDefaultLogo.value = 'Y';

    	    fileName.textContent = labelText || '기본 로고 사용';

    	    preview.classList.remove('has-image');

    	    /*
    	     * CSS에 background: ... !important가 있어서
    	     * 일반 backgroundImage = '' 방식으로는 확실히 초기화되지 않을 수 있음
    	     */
    	    preview.style.removeProperty('background-image');
    	    preview.style.removeProperty('background-size');
    	    preview.style.removeProperty('background-position');
    	    preview.style.removeProperty('background-repeat');

    	    ensureLogoText();
    	  }

    	  function showLogoPreview(imageSrc) {
    	    useDefaultLogo.value = 'N';

    	    /*
    	     * CSS의 background !important보다 이 값이 우선되도록
    	     * inline style에도 important를 직접 부여
    	     */
    	    preview.style.setProperty('background-image', 'url("' + imageSrc + '")', 'important');
    	    preview.style.setProperty('background-size', 'cover', 'important');
    	    preview.style.setProperty('background-position', 'center', 'important');
    	    preview.style.setProperty('background-repeat', 'no-repeat', 'important');

    	    preview.classList.add('has-image');

    	    const initial = preview.querySelector('.cc-logo-initial');
    	    if (initial) {
    	      initial.remove();
    	    }
    	  }

    	  changeBtn.addEventListener('click', function() {
    	    fileInput.click();
    	  });

    	  resetBtn.addEventListener('click', function() {
    	    clearLogoPreview('기본 로고 사용');
    	  });

    	  fileInput.addEventListener('change', function() {
    	    const file = fileInput.files && fileInput.files[0];

    	    if (!file) {
    	      clearLogoPreview('선택된 파일 없음');
    	      useDefaultLogo.value = 'N';
    	      return;
    	    }

    	    const allowedTypes = ['image/jpeg', 'image/png'];
    	    const maxSize = 5 * 1024 * 1024;

    	    if (!allowedTypes.includes(file.type)) {
    	      alert('JPG, JPEG, PNG 파일만 업로드할 수 있습니다.');
    	      clearLogoPreview('선택된 파일 없음');
    	      useDefaultLogo.value = 'N';
    	      return;
    	    }

    	    if (file.size > maxSize) {
    	      alert('클럽 로고는 최대 5MB까지 업로드할 수 있습니다.');
    	      clearLogoPreview('선택된 파일 없음');
    	      useDefaultLogo.value = 'N';
    	      return;
    	    }

    	    fileName.textContent = file.name;

    	    const reader = new FileReader();

    	    reader.onload = function(e) {
    	      showLogoPreview(e.target.result);
    	    };

    	    reader.onerror = function() {
    	      alert('이미지 미리보기를 불러오지 못했습니다.');
    	      clearLogoPreview('선택된 파일 없음');
    	      useDefaultLogo.value = 'N';
    	    };

    	    reader.readAsDataURL(file);
    	  });
    	}

    /* submit 전 region 동기화 */
    const form = document.getElementById('clubCreateForm');

    if (form) {
      form.addEventListener('submit', function(event) {
        syncRegion();

        if (!region.value) {
          event.preventDefault();
          alert('활동 지역을 선택하세요.');
          sido.focus();
          return;
        }
      });
    }

  });
})();
</script>
<script>
(function() {
  document.addEventListener('DOMContentLoaded', function() {
    const form = document.querySelector('.cc-form');
    const nameInput = document.getElementById('name');
    const checkBtn = document.getElementById('clubNameCheckBtn');
    const msg = document.getElementById('clubNameMsg');

    let clubNameChecked = false;
    let checkedClubName = '';

    function setMessage(text, type) {
      msg.textContent = text;
      msg.className = 'cc-msg';

      if (type) {
        msg.classList.add(type);
      }
    }

    function validateClubName(name) {
      if (name.length === 0) {
        return '클럽명을 입력하세요.';
      }

      if (name.length < 2 || name.length > 50) {
        return '클럽명은 2자 이상 50자 이하로 입력하세요.';
      }

      if (!/^[가-힣a-zA-Z0-9 _-]+$/.test(name)) {
        return '클럽명은 한글, 영문, 숫자, 공백, -, _ 만 사용할 수 있습니다.';
      }

      return null;
    }

    nameInput.addEventListener('input', function() {
      clubNameChecked = false;
      checkedClubName = '';

      nameInput.classList.remove('success');
      nameInput.classList.remove('error');

      setMessage('클럽명 중복확인을 해주세요.', '');
    });

    checkBtn.addEventListener('click', function() {
      const name = nameInput.value.trim();
      const error = validateClubName(name);

      if (error) {
        clubNameChecked = false;
        checkedClubName = '';

        nameInput.classList.remove('success');
        nameInput.classList.add('error');

        setMessage(error, 'err');
        nameInput.focus();
        return;
      }

      checkBtn.disabled = true;
      checkBtn.textContent = '확인중...';

      fetch('${ctx}/user/team/createForm.do?mode=checkName', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8'
        },
        body: 'name=' + encodeURIComponent(name)
      })
      .then(function(response) {
        if (!response.ok) {
          throw new Error('network');
        }
        return response.json();
      })
      .then(function(param) {
        if (param.result === 'notFound') {
          clubNameChecked = true;
          checkedClubName = name;

          nameInput.classList.remove('error');
          nameInput.classList.add('success');

          setMessage(param.message || '사용 가능한 클럽명입니다.', 'ok');

        } else if (param.result === 'duplicated') {
          clubNameChecked = false;
          checkedClubName = '';

          nameInput.classList.remove('success');
          nameInput.classList.add('error');

          setMessage(param.message || '이미 사용 중인 클럽명입니다.', 'err');
          nameInput.focus();

        } else {
          clubNameChecked = false;
          checkedClubName = '';

          nameInput.classList.remove('success');
          nameInput.classList.add('error');

          setMessage(param.message || '클럽명 중복확인 중 오류가 발생했습니다.', 'err');
        }
      })
      .catch(function() {
        clubNameChecked = false;
        checkedClubName = '';

        nameInput.classList.remove('success');
        nameInput.classList.add('error');

        setMessage('네트워크 오류가 발생했습니다. 다시 시도해주세요.', 'err');
      })
      .finally(function() {
        checkBtn.disabled = false;
        checkBtn.textContent = '중복확인';
      });
    });

    form.addEventListener('submit', function(event) {
      const name = nameInput.value.trim();
      const error = validateClubName(name);

      if (error) {
        event.preventDefault();

        nameInput.classList.remove('success');
        nameInput.classList.add('error');

        setMessage(error, 'err');
        nameInput.focus();
        return;
      }

      if (!clubNameChecked || checkedClubName !== name) {
        event.preventDefault();

        nameInput.classList.remove('success');
        nameInput.classList.add('error');

        setMessage('클럽명 중복확인을 완료해야 합니다.', 'err');
        nameInput.focus();
      }
    });
  });
})();
</script>
<script>
(function() {
  document.addEventListener('DOMContentLoaded', function() {
    const form = document.getElementById('clubCreateForm');

    if (!form) {
      return;
    }

    const $ = function(id) {
      return document.getElementById(id);
    };

    const progressPct = $('clubCreateProgressPct');
    const progressFill = $('clubCreateProgressFill');
    const progressStatus = $('clubCreateProgressStatus');
    const progressItems = Array.prototype.slice.call(
      document.querySelectorAll('[data-cc-progress]')
    );

    const requiredKeys = ['name', 'region', 'descri', 'max_number'];

    const defaultNums = {};

    progressItems.forEach(function(item) {
      const key = item.getAttribute('data-cc-progress');
      const num = item.querySelector('.ccpi-num');

      if (key && num) {
        defaultNums[key] = num.textContent;
      }
    });

    function getValue(id) {
      const el = $(id);
      return el && el.value ? el.value.trim() : '';
    }

    function isNameDone() {
      const nameInput = $('name');

      return Boolean(
        nameInput &&
        nameInput.value.trim().length >= 2 &&
        nameInput.classList.contains('success')
      );
    }

    function isLogoDone() {
      const fileInput = $('clubLogoFile');
      const useDefaultLogo = $('useDefaultLogo');

      return Boolean(
        fileInput && fileInput.files && fileInput.files.length > 0 ||
        useDefaultLogo && useDefaultLogo.value === 'Y'
      );
    }

    function getDoneMap() {
      return {
        name: isNameDone(),
        region: getValue('region').length > 0,
        descri: getValue('descri').length > 0,
        max_number: getValue('max_number').length > 0,
        logo: isLogoDone()
      };
    }

    function updateDescriCounter() {
      const descri = $('descri');
      const counter = $('descriCounter');

      if (!descri || !counter) {
        return;
      }

      const len = descri.value.length;
      counter.textContent = len + ' / 4000자';

      if (len > 3600) {
        counter.style.color = '#dc2626';
      } else if (len > 0) {
        counter.style.color = '#15803d';
      } else {
        counter.style.color = '';
      }
    }

    function updateProgress() {
      const doneMap = getDoneMap();

      const doneRequiredCount = requiredKeys.filter(function(key) {
        return doneMap[key];
      }).length;

      const pct = Math.round(doneRequiredCount / requiredKeys.length * 100);
      const firstPending = requiredKeys.find(function(key) {
        return !doneMap[key];
      });

      if (progressPct) {
        progressPct.textContent = pct + '%';
      }

      if (progressFill) {
        progressFill.style.width = pct + '%';
      }

      if (progressStatus) {
        if (pct === 100) {
          progressStatus.textContent = '필수 정보가 모두 완료됐습니다. 클럽 생성이 가능합니다.';
        } else {
          progressStatus.textContent =
            '필수 항목 ' + doneRequiredCount + ' / ' + requiredKeys.length + ' 완료';
        }
      }

      progressItems.forEach(function(item) {
        const key = item.getAttribute('data-cc-progress');
        const num = item.querySelector('.ccpi-num');
        const done = Boolean(doneMap[key]);
        const current = key === firstPending;

        item.classList.toggle('done', done);
        item.classList.toggle('current', !done && current);

        if (num) {
          num.textContent = done ? '✓' : defaultNums[key];
        }
      });

      updateDescriCounter();
    }

    /* 오른쪽 진행도 항목 클릭 시 해당 입력칸으로 이동 */
    progressItems.forEach(function(item) {
      item.addEventListener('click', function() {
        const targetId = item.getAttribute('data-focus-target');
        const target = $(targetId);

        if (!target) {
          return;
        }

        target.scrollIntoView({
          behavior: 'smooth',
          block: 'center'
        });

        setTimeout(function() {
          try {
            target.focus();
          } catch (e) {}
        }, 280);
      });
    });

    /* 입력/선택 변화 감지 */
    form.addEventListener('input', updateProgress, true);
    form.addEventListener('change', updateProgress, true);

    /* 클럽명 중복확인은 비동기 fetch 후 success/error class가 바뀌므로 class 변화 감지 */
    const nameInput = $('name');

    if (nameInput) {
      const nameObserver = new MutationObserver(updateProgress);

      nameObserver.observe(nameInput, {
        attributes: true,
        attributeFilter: ['class']
      });
    }

    /* 중복확인 버튼 클릭 직후에도 몇 번 갱신 */
    const checkBtn = $('clubNameCheckBtn');

    if (checkBtn) {
      checkBtn.addEventListener('click', function() {
        setTimeout(updateProgress, 80);
        setTimeout(updateProgress, 450);
        setTimeout(updateProgress, 1000);
      });
    }

    /* 로고 초기화 버튼 클릭 반영 */
    const resetBtn = $('clubLogoResetBtn');

    if (resetBtn) {
      resetBtn.addEventListener('click', function() {
        setTimeout(updateProgress, 80);
      });
    }

    updateProgress();
  });
})();
</script>
<%@ include file="/WEB-INF/views/common/footer.jsp"%>
