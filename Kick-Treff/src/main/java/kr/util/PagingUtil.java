package kr.util;

public class PagingUtil {
	private int startRow;
	private int endRow;
	private StringBuffer page;

	public PagingUtil(int currentPage,int count, int rowCount) {
		this(null,null,currentPage,count,rowCount,0,null,null);
	}

	public PagingUtil(int currentPage, int count, int rowCount,
			int pageCount, String pageUrl) {
		this(null,null,currentPage,count,rowCount,pageCount,pageUrl,null);
	}

	public PagingUtil(int currentPage, int count, int rowCount,
			int pageCount, String pageUrl, String addKey) {
		this(null,null,currentPage,count,rowCount,pageCount,pageUrl,addKey);
	}

	public PagingUtil(String keyfield, String keyword,
			int currentPage, int count, int rowCount,
			int pageCount,String pageUrl) {
		this(keyfield,keyword,currentPage,count,rowCount,pageCount,pageUrl,null);
	}

	public PagingUtil(String keyfield, String keyword,
			int currentPage, int count, int rowCount,
			int pageCount,String pageUrl,String addKey) {

		if(currentPage < 1) currentPage = 1;

		startRow = (currentPage - 1) * rowCount + 1;
		endRow = currentPage * rowCount;

		if(count > 0) {
			page = new StringBuffer();

			int pageCnt = count / rowCount +
					(count % rowCount == 0 ? 0 : 1);

			int startPage =
					(currentPage - 1) / pageCount * pageCount + 1;

			int endPage = startPage + pageCount - 1;

			if(endPage > pageCnt) endPage = pageCnt;

			page.append("<div class='anl-pagination'>");

			// 이전
			if(startPage > pageCount) {
				page.append("<a class='anl-page-btn' href=");
				page.append(pageUrl);
				page.append("?pageNum=");
				page.append(startPage - pageCount);

				if(keyfield != null && keyword != null) {
					page.append("&keyfield=");
					page.append(keyfield);
					page.append("&keyword=");
					page.append(keyword);
				}

				if(addKey != null) {
					page.append(addKey);
				}

				page.append(">‹</a>");
			}

			// 페이지 번호
			for(int i=startPage;i<=endPage;i++) {
				if(i == currentPage) {
					page.append(
						"<span class='anl-page-num active'>"
						+ i +
						"</span>"
					);
				}else {
					page.append("<a class='anl-page-num' href=");
					page.append(pageUrl);
					page.append("?pageNum=");
					page.append(i);

					if(keyfield != null && keyword != null) {
						page.append("&keyfield=");
						page.append(keyfield);
						page.append("&keyword=");
						page.append(keyword);
					}

					if(addKey != null) {
						page.append(addKey);
					}

					page.append(">");
					page.append(i);
					page.append("</a>");
				}
			}

			// 다음
			if(endPage < pageCnt) {
				page.append("<a class='anl-page-btn' href=");
				page.append(pageUrl);
				page.append("?pageNum=");
				page.append(startPage + pageCount);

				if(keyfield != null && keyword != null) {
					page.append("&keyfield=");
					page.append(keyfield);
					page.append("&keyword=");
					page.append(keyword);
				}

				if(addKey != null) {
					page.append(addKey);
				}

				page.append(">›</a>");
			}

			page.append("</div>");
		}
	}

	public int getStartRow() {
		return startRow;
	}

	public int getEndRow() {
		return endRow;
	}

	public String getPage() {
		return page.toString();
	}
}