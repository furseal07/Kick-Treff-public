<%@ page pageEncoding="UTF-8" %>

<div class="bs-ticker bs-ticker--flap dual cat-board"
     id="ktTicker"
     aria-live="polite"
     aria-label="실시간 매치 소식">

  <div class="bs-ticker-dual">

    <!-- 왼쪽 티커: 경기 / 결과 / 신규 매치 -->
    <div class="bs-ticker-pane">
      <span class="bs-ticker-cat" id="ktTickerCatLeft">MATCH</span>

      <div class="bs-ticker-stage" id="ktTickerStageLeft"></div>

      <div class="bs-ticker-data" id="ktTickerDataLeft" hidden>
        <span data-cat="MATCH">서울FC 3 : 1 강남UTD</span>
        <span data-cat="RESULT">성남 블루윙즈 1 : 3 강남 번개풋살</span>
        <span data-cat="NEW">5/27 잠실 풋살 아레나 모집중</span>
      </div>
    </div>

    <!-- 가운데 구분선 -->
    <div class="bs-ticker-vline"></div>

    <!-- 오른쪽 티커: MOM / 명예회원 / 랭킹 -->
    <div class="bs-ticker-pane">
      <span class="bs-ticker-cat" id="ktTickerCatRight">MOM</span>

      <div class="bs-ticker-stage" id="ktTickerStageRight"></div>

      <div class="bs-ticker-data" id="ktTickerDataRight" hidden>
        <span data-cat="MOM"><c:out value="${empty MOM ? '알로하' : MOM}" /> · 서울FC · 득표 12회</span>
        <span data-cat="HONOR">매너왕박지성 · 매너점수 38</span>
        <span data-cat="RANK">태오택티 · 골 8 · TOP 1</span>
      </div>
    </div>

  </div>
</div>

<script>
(function () {
  var root = document.getElementById('ktTicker');
  if (!root) return;

  /*
    header가 다시 include되거나 AJAX로 들어올 때
    interval 중복 실행 방지
  */
  if (root.dataset.ready === '1') return;
  root.dataset.ready = '1';

  var reduceMotion =
    window.matchMedia &&
    window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  function createFlapTicker(stageId, dataId, catId) {
    var stage = document.getElementById(stageId);
    var dataBox = document.getElementById(dataId);
    var catBox = document.getElementById(catId);

    if (!stage || !dataBox || !catBox) return null;

    var nodes = dataBox.querySelectorAll('span');
    var messages = [];

    for (var i = 0; i < nodes.length; i++) {
      var text = (nodes[i].textContent || '').trim();
      var cat = nodes[i].getAttribute('data-cat') || 'LIVE';

      if (text) {
        messages.push({
          cat: cat,
          text: text
        });
      }
    }

    if (!messages.length) return null;

    var index = 0;

    var STEP_IN = 0.03;
    var STEP_OUT = 0.018;

    function setCategory(cat) {
      catBox.classList.remove('is-cat-change');

      /*
        같은 애니메이션 반복 실행을 위해 reflow 발생
      */
      void catBox.offsetWidth;

      catBox.textContent = cat;
      catBox.classList.add('is-cat-change');
    }

    function isNarrowChar(ch) {
      return ch === '·' ||
             ch === ':' ||
             ch === '-' ||
             ch === '/' ||
             ch === '|' ||
             ch === '.';
    }

    function renderMessage(item) {
      stage.innerHTML = '';
      setCategory(item.cat);

      var chars = Array.from(item.text);
      var cellIndex = 0;

      for (var i = 0; i < chars.length; i++) {
        var ch = chars[i];

        /*
          공백은 셀을 만들지 않고 gap으로 처리
          첨부 CSS의 .flap-gap 구조 적용
        */
        if (ch === ' ') {
          var gap = document.createElement('span');
          gap.className = 'flap-gap';
          stage.appendChild(gap);
          continue;
        }

        var cell = document.createElement('span');
        cell.className = 'flap-cell';

        if (isNarrowChar(ch)) {
          cell.className += ' is-narrow';
        }

        if (!reduceMotion) {
          cell.className += ' is-flap-in';
          cell.style.animationDelay = (cellIndex * STEP_IN) + 's';
        }

        cell.textContent = ch;
        stage.appendChild(cell);

        cellIndex++;
      }
    }

    function next() {
      var cells = stage.querySelectorAll('.flap-cell');

      if (!cells.length || reduceMotion) {
        renderMessage(messages[index]);
        index = (index + 1) % messages.length;
        return;
      }

      for (var i = 0; i < cells.length; i++) {
        cells[i].classList.remove('is-flap-in');
        cells[i].classList.add('is-flap-out');
        cells[i].style.animationDelay = (i * STEP_OUT) + 's';
      }

      setTimeout(function () {
        renderMessage(messages[index]);
        index = (index + 1) % messages.length;
      }, 430);
    }

    renderMessage(messages[index]);
    index = (index + 1) % messages.length;

    return {
      next: next
    };
  }

  var leftTicker = createFlapTicker(
    'ktTickerStageLeft',
    'ktTickerDataLeft',
    'ktTickerCatLeft'
  );

  var rightTicker = createFlapTicker(
    'ktTickerStageRight',
    'ktTickerDataRight',
    'ktTickerCatRight'
  );

  if (!leftTicker && !rightTicker) return;

  setInterval(function () {
    if (leftTicker) leftTicker.next();
    if (rightTicker) rightTicker.next();
  }, 3800);
})();
</script>