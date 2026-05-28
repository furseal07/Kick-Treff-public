<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>
<%--
  ════════════════════════════════════════════════════════════════
   USR-MYP-01.02 · users/myPageUpdateForm.jsp
   프로필 수정
   URL: /user/mypage/updateForm.do
  ════════════════════════════════════════════════════════════════
--%>
<c:set var="pageTitle"  value="프로필 수정" />
<c:set var="useSidebar" value="user" />
<c:set var="activeSide" value="mypage-edit" />
<c:set var="pageCss"    value="mypage-update.css" />

<%@ include file="/WEB-INF/views/common/header.jsp" %>

<c:set var="profileInitial" value="K" />
<c:if test="${not empty profile.nickname}">
  <c:set var="profileInitial" value="${fn:substring(profile.nickname, 0, 1)}" />
</c:if>

<c:set var="mpeTierLabel" value="${profile.tierLabel}" />
<c:if test="${empty mpeTierLabel}">
  <c:set var="mpeTierLabel" value="UNRANKED" />
</c:if>

<div class="mpe-page">

	<section class="mpe-hero">
	  <div class="mpe-hero-main">
	
	    <div class="mpe-eyebrow">MY PAGE EDIT</div>
	    <h1 class="mpe-title">
	      프로필 수정
	    </h1>
	    <p class="mpe-desc">
	      닉네임, 연락처, 주소, 포지션 정보를 수정합니다.
	      아이디, 이름, 가입일, 티어 점수는 변경할 수 없습니다.
	    </p>
	
	    <div class="mpe-tags mpe-hero-tags">
	
	      <span class="mpe-tag mpe-tier-tag tier-${fn:toLowerCase(mpeTierLabel)}">
	        <c:out value="${mpeTierLabel}" />
	      </span>
	
	      <span class="mpe-hero-sep">/</span>
	
	      <span class="mpe-tag mpe-profile-chip">
	        <span class="mpe-tag-key">상태 :</span>
	        <strong class="mpe-tag-value">프로필 수정</strong>
	      </span>
	
	      <span class="mpe-hero-sep">/</span>
	
	      <span class="mpe-tag mpe-id-chip">
	        <span class="mpe-tag-key">아이디 :</span>
	        <strong class="mpe-tag-value">@<c:out value="${profile.loginId}" /></strong>
	      </span>
	
	    </div>
	
	  </div>
	
	  <div class="mpe-profile-card">
	    <c:choose>
	      <c:when test="${not empty profile.profileImage}">
	        <div class="mpe-avatar image"
	             style="background-image:url('${ctx}${profile.profileImage}');"></div>
	      </c:when>
	
	      <c:otherwise>
	        <div class="mpe-avatar">
	          <c:out value="${profileInitial}" />
	        </div>
	      </c:otherwise>
	    </c:choose>
	
	    <div class="mpe-profile-name">
	      <c:out value="${profile.nickname}" />
	    </div>
	
	    <div class="mpe-profile-id">
	      @<c:out value="${profile.loginId}" />
	    </div>
	
	    <div class="mpe-profile-role">
	      프로필 수정 모드
	    </div>
	  </div>
	</section>

  <c:if test="${not empty errorMsg}">
    <div class="mpe-alert error">
      <span class="ic">✕</span>
      <div>
        <div class="title">프로필 수정 실패</div>
        <div class="msg"><c:out value="${errorMsg}"/></div>
      </div>
    </div>
  </c:if>

  <form class="mpe-form" id="profileUpdateForm" method="post" action="${ctx}/user/mypage/update.do" enctype="multipart/form-data">

    <section class="mpe-grid">

      <div class="mpe-left">
        <div class="mpe-panel">
          <div class="mpe-panel-head">
            <div class="mpe-panel-title">수정 불가 정보</div>
          </div>
          <div class="mpe-info-list readonly">
            <div class="mpe-info-row">
              <div class="label">아이디</div>
              <div class="value mono"><c:out value="${profile.loginId}"/></div>
            </div>
            <div class="mpe-info-row">
              <div class="label">이름</div>
              <div class="value"><c:out value="${profile.name}"/></div>
            </div>
            <div class="mpe-info-row">
              <div class="label">성별</div>
              <div class="value"><c:out value="${profile.genderLabel}"/></div>
            </div>
            <div class="mpe-info-row">
              <div class="label">생년월일</div>
              <div class="value"><fmt:formatDate value="${profile.birthDate}" pattern="yyyy.MM.dd"/></div>
            </div>
            <div class="mpe-info-row">
              <div class="label">가입일</div>
              <div class="value"><fmt:formatDate value="${profile.createdAt}" pattern="yyyy.MM.dd"/></div>
            </div>
            <div class="mpe-info-row">
              <div class="label">티어</div>
              <div class="value"><span class="mpe-tier tier-${fn:toLowerCase(profile.tierLabel)}"><c:out value="${profile.tierLabel}"/></span></div>
            </div>
            <div class="mpe-info-row">
              <div class="label">티어 점수</div>
              <div class="value mono"><fmt:formatNumber value="${profile.tierScore}" pattern="#,#00"/></div>
            </div>
          </div>
        </div>

        <div class="mpe-panel guide">
          <div class="mpe-panel-head">
            <div class="mpe-panel-title">수정 안내</div>
          </div>
          <ul class="mpe-guide-list">
            <li>닉네임은 한글, 영문, 숫자 2~20자로 입력합니다.</li>
            <li>주 포지션은 반드시 1개 선택해야 합니다.</li>
            <li>부 포지션은 최대 3개까지 선택할 수 있으며 주 포지션과 중복될 수 없습니다.</li>
            <li>프로필 이미지 파일 업로드는 별도 기능으로 연동 예정입니다. 현재는 이미지 경로만 저장합니다.</li>
          </ul>
        </div>
      </div>

      <div class="mpe-right">
        <div class="mpe-panel">
          <div class="mpe-panel-head">
            <div class="mpe-panel-title">기본 프로필</div>
          </div>

          <div class="mpe-fields">
            <div class="mpe-field">
              <label class="mpe-label" for="nickname">닉네임 <span>*</span></label>
              <div class="mpe-inline">
                <input class="mpe-input" type="text" id="nickname" name="nickname" maxlength="20" value="${profile.nickname}" autocomplete="off" required>
                <button class="mpe-check-btn" type="button" id="nicknameCheckBtn">중복확인</button>
              </div>
              <div class="mpe-help" id="nicknameMsg">닉네임 변경 시 중복확인이 필요합니다.</div>
            </div>

            <div class="mpe-field">
              <label class="mpe-label" for="email">이메일 <span>*</span></label>
              <input class="mpe-input" type="email" id="email" name="email" maxlength="100" value="${profile.email}" required>
              <div class="mpe-help">비밀번호 찾기와 서비스 알림에 사용됩니다.</div>
            </div>

            <div class="mpe-field">
              <label class="mpe-label" for="phone">전화번호 <span>*</span></label>
              <input class="mpe-input" type="tel" id="phone" name="phone" maxlength="13" value="${profile.phone}" placeholder="010-0000-0000" required>
              <div class="mpe-help">숫자만 입력해도 자동으로 하이픈이 적용됩니다.</div>
            </div>

            <div class="mpe-field">
  				<label class="mpe-label">
    				프로필 이미지 <span class="mpe-optional">선택</span>
  				</label>

			  <div class="mpe-profile-uploader">
			
			    <c:choose>
			      <c:when test="${not empty profile.profileImage}">
			        <div class="mpe-profile-preview has-image"
			             id="profileImagePreview"
			             style="background-image:url('${ctx}${profile.profileImage}');">
			        </div>
			      </c:when>
			      <c:otherwise>
			        <div class="mpe-profile-preview"
			             id="profileImagePreview">
			          <span class="mpe-profile-initial">
			            <c:out value="${fn:substring(profile.nickname, 0, 1)}" />
			          </span>
			        </div>
			      </c:otherwise>
			    </c:choose>
			
			    <div class="mpe-profile-controls">
			      <div class="mpe-profile-title">
			        <c:choose>
			          <c:when test="${not empty profile.profileImage}">
			            현재 프로필 이미지가 등록되어 있습니다.
			          </c:when>
			          <c:otherwise>
			            등록된 프로필 이미지가 없습니다.
			          </c:otherwise>
			        </c:choose>
			      </div>
			
			      <div class="mpe-profile-desc">
			        JPG, JPEG, PNG 파일만 업로드할 수 있습니다. 최대 5MB까지 가능합니다.
			      </div>
			
			      <div class="mpe-profile-actions">
			        <button type="button"
			                class="mpe-file-btn"
			                id="profileImageChangeBtn">
			          변경
			        </button>
			
			        <button type="button"
			                class="mpe-file-btn ghost"
			                id="profileImageDeleteBtn">
			          기본 이미지 사용
			        </button>
			      </div>
			
			      <div class="mpe-file-name" id="profileImageFileName">
			        선택된 파일 없음
			      </div>
			    </div>
			  </div>
			
			  <input type="file"
			         id="profileImageFile"
			         name="profileImageFile"
			         accept=".jpg,.jpeg,.png,image/jpeg,image/png"
			         style="display:none;">
			
			  <input type="hidden"
			         id="deleteProfileImage"
			         name="deleteProfileImage"
			         value="N">
			
			  <div class="mpe-help">
			    저장 시 선택한 이미지가 서버에 업로드되고, DB에는 이미지 경로만 저장됩니다.
			  </div>
			</div>
          </div>
        </div>

        <div class="mpe-panel">
		  <div class="mpe-panel-head">
		    <div class="mpe-panel-title">주소</div>
		  </div>
		
		  <div class="mpe-fields">
		
		    <div class="mpe-field zipcode">
		      <label class="mpe-label" for="zipcode">우편번호 <span>*</span></label>
		
		      <div class="mpe-address-row">
		        <input class="mpe-input"
		               type="text"
		               id="zipcode"
		               name="zipcode"
		               maxlength="5"
		               value="${profile.zipcode}"
		               placeholder="우편번호"
		               readonly
		               required>
		
		        <button type="button"
		                class="mpe-address-btn"
		                onclick="execDaumPostcode()">
		          주소 찾기
		        </button>
		      </div>
		
		      <div class="mpe-help">주소 찾기 버튼을 눌러 우편번호와 기본 주소를 입력하세요.</div>
		    </div>
		
		    <div class="mpe-field">
		      <label class="mpe-label" for="addressBasic">기본 주소 <span>*</span></label>
		      <input class="mpe-input"
		             type="text"
		             id="addressBasic"
		             name="addressBasic"
		             maxlength="200"
		             value="${profile.addressBasic}"
		             placeholder="주소 찾기 후 자동 입력됩니다"
		             readonly
		             required>
		      <div class="mpe-help">도로명 주소 또는 지번 주소가 자동 입력됩니다.</div>
		    </div>
		
		    <div class="mpe-field">
		      <label class="mpe-label" for="addressDetail">상세 주소 <span class="optional">선택</span></label>
		      <input class="mpe-input"
		             type="text"
		             id="addressDetail"
		             name="addressDetail"
		             maxlength="400"
		             value="${profile.addressDetail}"
		             placeholder="상세 주소 입력 예: 101동 1004호">
		      <div class="mpe-help">건물명, 동·호수 등 상세 주소를 입력하세요.</div>
		    </div>
		
		  </div>
		</div>

        <div class="mpe-panel">
          <div class="mpe-panel-head">
            <div class="mpe-panel-title">포지션</div>
          </div>

          <input type="hidden" id="mainPosition" name="mainPosition" value="${profile.mainPosition}">
          <input type="hidden" id="subPositions" name="subPositions" value="">

          <div class="mpe-pos-block">
            <div class="mpe-pos-title">주 포지션 <span>*</span></div>
            <div class="mpe-pos-row" id="mainPositionGroup">
              <button type="button" class="mpe-pos ${profile.mainPosition == 1 ? 'selected-main' : ''}" data-position="1"><strong>GK</strong><span>골키퍼</span></button>
              <button type="button" class="mpe-pos ${profile.mainPosition == 2 ? 'selected-main' : ''}" data-position="2"><strong>DF</strong><span>수비수</span></button>
              <button type="button" class="mpe-pos ${profile.mainPosition == 3 ? 'selected-main' : ''}" data-position="3"><strong>MF</strong><span>미드필더</span></button>
              <button type="button" class="mpe-pos ${profile.mainPosition == 4 ? 'selected-main' : ''}" data-position="4"><strong>FW</strong><span>공격수</span></button>
            </div>
          </div>

          <div class="mpe-pos-block">
            <div class="mpe-pos-title">부 포지션 <em>최대 3개</em></div>
            <div class="mpe-pos-row" id="subPositionGroup">
              <button type="button" class="mpe-pos" data-position="1"><strong>GK</strong><span>골키퍼</span></button>
              <button type="button" class="mpe-pos" data-position="2"><strong>DF</strong><span>수비수</span></button>
              <button type="button" class="mpe-pos" data-position="3"><strong>MF</strong><span>미드필더</span></button>
              <button type="button" class="mpe-pos" data-position="4"><strong>FW</strong><span>공격수</span></button>
            </div>
            <div class="mpe-help" id="positionMsg">주 포지션과 부 포지션은 중복 선택할 수 없습니다.</div>
          </div>
        </div>

        <div class="mpe-actions">
          <a class="mpe-btn ghost" href="${ctx}/user/mypage.do">취소</a>
          <button class="mpe-btn primary" type="submit">저장하기</button>
        </div>
      </div>
    </section>
  </form>

<!-- 우편번호 처리 시작 -->
<div id="postcodeLayer" class="mpe-postcode-layer">
  <img src="https://t1.daumcdn.net/postcode/resource/images/close.png"
       id="btnCloseLayer"
       class="mpe-postcode-close"
       onclick="closeDaumPostcode()"
       alt="닫기 버튼">
</div>

<script src="https://t1.daumcdn.net/mapjsapi/bundle/postcode/prod/postcode.v2.js"></script>
<script>
  var element_layer = document.getElementById('postcodeLayer');

  function closeDaumPostcode() {
    element_layer.style.display = 'none';
  }

  function execDaumPostcode() {
    new daum.Postcode({
      oncomplete: function(data) {
        var addr = '';
        var extraAddr = '';

        if (data.userSelectedType === 'R') {
          addr = data.roadAddress;
        } else {
          addr = data.jibunAddress;
        }

        if (data.userSelectedType === 'R') {
          if (data.bname !== '' && /[동|로|가]$/g.test(data.bname)) {
            extraAddr += data.bname;
          }

          if (data.buildingName !== '' && data.apartment === 'Y') {
            extraAddr += (extraAddr !== '' ? ', ' + data.buildingName : data.buildingName);
          }

          if (extraAddr !== '') {
            extraAddr = ' (' + extraAddr + ')';
          }
        }

        document.getElementById('zipcode').value = data.zonecode;
        document.getElementById('addressBasic').value = addr + extraAddr;
        document.getElementById('addressDetail').focus();

        /*
         * 혹시 다른 JS에서 input 이벤트를 감지하고 있다면 동작하도록 이벤트 발생.
         */
        document.getElementById('zipcode').dispatchEvent(new Event('input'));
        document.getElementById('addressBasic').dispatchEvent(new Event('input'));

        element_layer.style.display = 'none';
      },
      width: '100%',
      height: '100%',
      maxSuggestItems: 5
    }).embed(element_layer);

    element_layer.style.display = 'block';
    initLayerPosition();
  }

  function initLayerPosition() {
    var width = 420;
    var height = 520;
    var borderWidth = 4;

    element_layer.style.width = width + 'px';
    element_layer.style.height = height + 'px';
    element_layer.style.border = borderWidth + 'px solid #C9FF00';

    element_layer.style.left =
      (((window.innerWidth || document.documentElement.clientWidth) - width) / 2 - borderWidth) + 'px';

    element_layer.style.top =
      (((window.innerHeight || document.documentElement.clientHeight) - height) / 2 - borderWidth) + 'px';
  }
</script>
<!-- 우편번호 처리 끝 -->
  
  <script>
	(function() {
	  document.addEventListener('DOMContentLoaded', function() {
	    const changeBtn = document.getElementById('profileImageChangeBtn');
	    const deleteBtn = document.getElementById('profileImageDeleteBtn');
	    const fileInput = document.getElementById('profileImageFile');
	    const deleteInput = document.getElementById('deleteProfileImage');
	    const preview = document.getElementById('profileImagePreview');
	    const fileName = document.getElementById('profileImageFileName');
	
	    if (!changeBtn || !fileInput || !preview) {
	      return;
	    }
	
	    changeBtn.addEventListener('click', function() {
	      fileInput.click();
	    });
	
	    if (deleteBtn) {
	      deleteBtn.addEventListener('click', function() {
	        fileInput.value = '';
	        deleteInput.value = 'Y';
	        fileName.textContent = '기본 이미지 사용';
	
	        preview.style.backgroundImage = '';
	        preview.classList.remove('has-image');
	
	        if (!preview.querySelector('.mpe-profile-initial')) {
	          const span = document.createElement('span');
	          span.className = 'mpe-profile-initial';
	          span.textContent = 'U';
	          preview.appendChild(span);
	        }
	      });
	    }
	
	    fileInput.addEventListener('change', function() {
	      const file = fileInput.files[0];
	
	      if (!file) {
	        fileName.textContent = '선택된 파일 없음';
	        return;
	      }
	
	      const allowedTypes = ['image/jpeg', 'image/png'];
	      const maxSize = 5 * 1024 * 1024;
	
	      if (!allowedTypes.includes(file.type)) {
	        alert('JPG, JPEG, PNG 파일만 업로드할 수 있습니다.');
	        fileInput.value = '';
	        fileName.textContent = '선택된 파일 없음';
	        return;
	      }
	
	      if (file.size > maxSize) {
	        alert('프로필 이미지는 최대 5MB까지 업로드할 수 있습니다.');
	        fileInput.value = '';
	        fileName.textContent = '선택된 파일 없음';
	        return;
	      }
	
	      deleteInput.value = 'N';
	      fileName.textContent = file.name;
	
	      const reader = new FileReader();
	
	      reader.onload = function(e) {
	        preview.style.backgroundImage = "url('" + e.target.result + "')";
	        preview.classList.add('has-image');
	
	        const initial = preview.querySelector('.mpe-profile-initial');
	        if (initial) {
	          initial.remove();
	        }
	      };
	
	      reader.readAsDataURL(file);
	    });
	  });
	})();
	</script>
</div>

<script>
(function() {
  document.addEventListener('DOMContentLoaded', function() {
    const form = document.getElementById('profileUpdateForm');
    const nicknameInput = document.getElementById('nickname');
    const nicknameBtn = document.getElementById('nicknameCheckBtn');
    const nicknameMsg = document.getElementById('nicknameMsg');
    const phoneInput = document.getElementById('phone');
    const mainHidden = document.getElementById('mainPosition');
    const subHidden = document.getElementById('subPositions');
    const mainGroup = document.getElementById('mainPositionGroup');
    const subGroup = document.getElementById('subPositionGroup');
    const positionMsg = document.getElementById('positionMsg');

    const originalNickname = nicknameInput.value.trim();
    let nicknameChecked = originalNickname.length > 0;
    let checkedNickname = originalNickname;
    let mainPosition = parseInt(mainHidden.value || '0', 10);
    let subPositions = [];

    <c:if test="${not empty profile.subPositions}">
      <c:forEach var="sub" items="${profile.subPositions}">
        subPositions.push(${sub});
      </c:forEach>
    </c:if>

    function setNicknameMessage(text, type) {
      nicknameMsg.textContent = text;
      nicknameMsg.className = 'mpe-help';
      if (type) nicknameMsg.classList.add(type);
    }

    function validNickname(name) {
      return /^[가-힣a-zA-Z0-9]{2,20}$/.test(name);
    }

    function renderPositions() {
      mainHidden.value = mainPosition > 0 ? String(mainPosition) : '';
      subPositions = subPositions.filter(function(pos) { return pos !== mainPosition; }).slice(0, 3);
      subHidden.value = subPositions.join(',');

      mainGroup.querySelectorAll('.mpe-pos').forEach(function(btn) {
        const pos = parseInt(btn.dataset.position, 10);
        btn.classList.toggle('selected-main', pos === mainPosition);
      });

      subGroup.querySelectorAll('.mpe-pos').forEach(function(btn) {
        const pos = parseInt(btn.dataset.position, 10);
        btn.classList.toggle('disabled', pos === mainPosition);
        btn.classList.toggle('selected-sub', subPositions.indexOf(pos) !== -1);
      });
    }

    nicknameInput.addEventListener('input', function() {
      const value = nicknameInput.value.trim();

      if (value === originalNickname) {
        nicknameChecked = true;
        checkedNickname = value;
        setNicknameMessage('현재 사용 중인 닉네임입니다.', 'ok');
        nicknameInput.classList.remove('error');
        nicknameInput.classList.add('success');
      } else {
        nicknameChecked = false;
        checkedNickname = '';
        setNicknameMessage('닉네임 변경 시 중복확인이 필요합니다.', '');
        nicknameInput.classList.remove('success');
        nicknameInput.classList.remove('error');
      }
    });

    nicknameBtn.addEventListener('click', function() {
      const nickname = nicknameInput.value.trim();

      if (!validNickname(nickname)) {
        nicknameChecked = false;
        checkedNickname = '';
        nicknameInput.classList.remove('success');
        nicknameInput.classList.add('error');
        setNicknameMessage('닉네임은 한글, 영문, 숫자 2~20자로 입력하세요.', 'err');
        nicknameInput.focus();
        return;
      }

      nicknameBtn.disabled = true;
      nicknameBtn.textContent = '확인중...';

      fetch('${ctx}/user/mypage/updateForm.do?mode=checkNickname', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8'
        },
        body: 'nickname=' + encodeURIComponent(nickname)
      })
      .then(function(response) {
        if (!response.ok) throw new Error('network');
        return response.json();
      })
      .then(function(data) {
        if (data.result === 'notFound') {
          nicknameChecked = true;
          checkedNickname = nickname;
          nicknameInput.classList.remove('error');
          nicknameInput.classList.add('success');
          setNicknameMessage(data.message || '사용 가능한 닉네임입니다.', 'ok');
        } else {
          nicknameChecked = false;
          checkedNickname = '';
          nicknameInput.classList.remove('success');
          nicknameInput.classList.add('error');
          setNicknameMessage(data.message || '이미 사용 중인 닉네임입니다.', 'err');
        }
      })
      .catch(function() {
        nicknameChecked = false;
        checkedNickname = '';
        nicknameInput.classList.remove('success');
        nicknameInput.classList.add('error');
        setNicknameMessage('중복확인 중 오류가 발생했습니다.', 'err');
      })
      .finally(function() {
        nicknameBtn.disabled = false;
        nicknameBtn.textContent = '중복확인';
      });
    });

    phoneInput.addEventListener('input', function() {
      let value = phoneInput.value.replace(/[^0-9]/g, '').slice(0, 11);
      if (value.length > 7) {
        value = value.replace(/^(\d{3})(\d{4})(\d{0,4}).*/, '$1-$2-$3');
      } else if (value.length > 3) {
        value = value.replace(/^(\d{3})(\d{0,4}).*/, '$1-$2');
      }
      phoneInput.value = value;
    });

    mainGroup.querySelectorAll('.mpe-pos').forEach(function(btn) {
      btn.addEventListener('click', function() {
        mainPosition = parseInt(btn.dataset.position, 10);
        renderPositions();
      });
    });

    subGroup.querySelectorAll('.mpe-pos').forEach(function(btn) {
      btn.addEventListener('click', function() {
        const pos = parseInt(btn.dataset.position, 10);

        if (pos === mainPosition) {
          positionMsg.textContent = '주 포지션과 부 포지션은 중복 선택할 수 없습니다.';
          positionMsg.className = 'mpe-help err';
          return;
        }

        const index = subPositions.indexOf(pos);
        if (index >= 0) {
          subPositions.splice(index, 1);
        } else {
          if (subPositions.length >= 3) {
            positionMsg.textContent = '부 포지션은 최대 3개까지 선택할 수 있습니다.';
            positionMsg.className = 'mpe-help err';
            return;
          }
          subPositions.push(pos);
        }

        positionMsg.textContent = '주 포지션과 부 포지션은 중복 선택할 수 없습니다.';
        positionMsg.className = 'mpe-help';
        renderPositions();
      });
    });

    form.addEventListener('submit', function(event) {
      const nickname = nicknameInput.value.trim();

      if (!validNickname(nickname)) {
        event.preventDefault();
        setNicknameMessage('닉네임은 한글, 영문, 숫자 2~20자로 입력하세요.', 'err');
        nicknameInput.focus();
        return;
      }

      if (!nicknameChecked || checkedNickname !== nickname) {
        event.preventDefault();
        setNicknameMessage('닉네임 중복확인을 완료하세요.', 'err');
        nicknameInput.focus();
        return;
      }

      if (!mainPosition || mainPosition < 1 || mainPosition > 4) {
        event.preventDefault();
        positionMsg.textContent = '주 포지션을 선택하세요.';
        positionMsg.className = 'mpe-help err';
        return;
      }

      renderPositions();
    });

    renderPositions();
  });
})();
</script>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
