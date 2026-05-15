package kr.util;

public class PagingUtil {
    private int startRow;
    private int endRow;
    private StringBuffer page = new StringBuffer();

    public PagingUtil(int currentPage, int count, int rowCount) {
        this(null, null, currentPage, count, rowCount, 0, null, null);
    }

    public PagingUtil(int currentPage, int count, int rowCount,
                      int pageCount, String pageUrl) {
        this(null, null, currentPage, count, rowCount, pageCount, pageUrl, null);
    }

    public PagingUtil(int currentPage, int count, int rowCount,
                      int pageCount, String pageUrl, String addKey) {
        this(null, null, currentPage, count, rowCount, pageCount, pageUrl, addKey);
    }

    public PagingUtil(String keyfield, String keyword,
                      int currentPage, int count, int rowCount,
                      int pageCount, String pageUrl) {
        this(keyfield, keyword, currentPage, count, rowCount, pageCount, pageUrl, null);
    }

    public PagingUtil(String keyfield, String keyword,
                      int currentPage, int count, int rowCount,
                      int pageCount, String pageUrl, String addKey) {

        if (currentPage < 1) currentPage = 1;

        String subUrl = "";

        if (keyword != null && !"".equals(keyword)) {
            subUrl += "&keyfield=" + keyfield + "&keyword=" + keyword;
        }

        if (addKey != null) {
            subUrl += addKey;
        }

        int totalPage = 0;

        if (count > 0) {
            totalPage = (int) Math.ceil((double) count / rowCount);
        } else {
            totalPage = 1;
        }

        if (currentPage > totalPage) {
            currentPage = totalPage;
        }

        startRow = (currentPage - 1) * rowCount + 1;
        endRow = currentPage * rowCount;

        // count가 0이면 페이지 번호 만들 필요 없음
        if (count <= 0) {
            return;
        }

        if (pageCount <= 0) {
            page.append("<div class='anl-pagination'>");
            page.append("<span class='anl-page-warning'>pageCount는 1 이상이어야 합니다.</span>");
            page.append("</div>");
            return;
        }

        int startPage = (currentPage - 1) / pageCount * pageCount + 1;
        int endPage = startPage + pageCount - 1;

        if (endPage > totalPage) {
            endPage = totalPage;
        }

        page.append("<div class='anl-pagination'>");

        // 이전 블록
        if (startPage > pageCount) {
            page.append("<a class='anl-page-btn' href='");
            page.append(pageUrl);
            page.append("?pageNum=");
            page.append(startPage - pageCount);
            page.append(subUrl);
            page.append("'>‹</a>");
        }

        // 페이지 번호
        for (int i = startPage; i <= endPage; i++) {
            if (i == currentPage) {
                page.append("<span class='anl-page-num active'>");
                page.append(i);
                page.append("</span>");
            } else {
                page.append("<a class='anl-page-num' href='");
                page.append(pageUrl);
                page.append("?pageNum=");
                page.append(i);
                page.append(subUrl);
                page.append("'>");
                page.append(i);
                page.append("</a>");
            }
        }

        // 다음 블록
        if (endPage < totalPage) {
            page.append("<a class='anl-page-btn' href='");
            page.append(pageUrl);
            page.append("?pageNum=");
            page.append(startPage + pageCount);
            page.append(subUrl);
            page.append("'>›</a>");
        }

        page.append("</div>");
    }

    public String getPage() {
        return page.toString();
    }

    public int getStartRow() {
        return startRow;
    }

    public int getEndRow() {
        return endRow;
    }
}