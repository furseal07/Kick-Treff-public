package kr.rank.action;

import java.net.URLEncoder;
import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.controller.Action;
import kr.rank.dao.RankDAO;
import kr.rank.vo.RankVO;
import kr.users.vo.UsersVO;
import kr.util.PagingUtil;

public class RankListAction implements Action {

	private static final int ROW_COUNT = 20;
	private static final int PAGE_COUNT = 10;

	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

		String type = normalize(request.getParameter("type"), "player");
		String sport = normalize(request.getParameter("sport"), "all");
		String period = normalize(request.getParameter("period"), "all");
		String metric = normalize(request.getParameter("metric"), null);

		if (!"team".equals(type)) {
			type = "player";
		}

		if (!"soccer".equals(sport) && !"futsal".equals(sport)) {
			sport = "all";
		}

		if (!"quarter".equals(period) && !"year".equals(period)) {
			period = "all";
		}

		if ("team".equals(type)) {
			metric = normalizeTeamMetric(metric);
		} else {
			metric = normalizePlayerMetric(metric);
		}

		int currentPage = parsePage(request.getParameter("pageNum"));

		RankDAO dao = RankDAO.getInstance();

		int totalCount = 0;
		List<RankVO> rankList = null;
		List<RankVO> topRanks = null;

		if ("team".equals(type)) {
			totalCount = dao.getTeamRankCount(sport, metric, period);

			PagingUtil page = new PagingUtil(
					currentPage,
					totalCount,
					ROW_COUNT,
					PAGE_COUNT,
					request.getContextPath() + "/com/rank/list.do",
					buildAddKey(type, sport, metric, period)
			);

			rankList = dao.getTeamRanks(sport, metric, period, page.getStartRow(), page.getEndRow());
			topRanks = dao.getTeamRanks(sport, metric, period, 1, 3);

			request.setAttribute("teamRanks", rankList);
			request.setAttribute("pagingHtml", page.getPage());

		} else {
			totalCount = dao.getPlayerRankCount(sport, metric, period);

			PagingUtil page = new PagingUtil(
					currentPage,
					totalCount,
					ROW_COUNT,
					PAGE_COUNT,
					request.getContextPath() + "/com/rank/list.do",
					buildAddKey(type, sport, metric, period)
			);

			rankList = dao.getPlayerRanks(sport, metric, period, page.getStartRow(), page.getEndRow());
			topRanks = dao.getPlayerRanks(sport, metric, period, 1, 3);

			UsersVO loginUser = (UsersVO) request.getSession().getAttribute("loginUser");

			if (loginUser != null && loginUser.getUser_num() != null) {
				RankVO myRank = dao.getMyPlayerRank(
						loginUser.getUser_num().intValue(),
						sport,
						metric,
						period
				);
				request.setAttribute("myRank", myRank);
			}

			request.setAttribute("playerRanks", rankList);
			request.setAttribute("pagingHtml", page.getPage());
		}

		request.setAttribute("topRanks", topRanks);

		request.setAttribute("rankType", type);
		request.setAttribute("sport", sport);
		request.setAttribute("metric", metric);
		request.setAttribute("period", period);
		request.setAttribute("currentPage", currentPage);
		request.setAttribute("totalCount", totalCount);

		request.setAttribute("metricLabel", getMetricLabel(type, metric));
		request.setAttribute("sportLabel", getSportLabel(sport));
		request.setAttribute("periodLabel", getPeriodLabel(period));

		return "rank/list.jsp";
	}

	private String normalize(String value, String defaultValue) {
		if (value == null || value.trim().isEmpty()) {
			return defaultValue;
		}
		return value.trim();
	}

	private int parsePage(String pageNum) {
		try {
			int page = Integer.parseInt(pageNum);
			return page < 1 ? 1 : page;
		} catch (Exception e) {
			return 1;
		}
	}

	private String normalizePlayerMetric(String metric) {
		if ("assist".equals(metric)
				|| "point".equals(metric)
				|| "manner".equals(metric)
				|| "mom".equals(metric)) {
			return metric;
		}

		return "goal";
	}

	private String normalizeTeamMetric(String metric) {
		if ("winRate".equals(metric)
				|| "goal".equals(metric)
				|| "avgGoal".equals(metric)
				|| "played".equals(metric)) {
			return metric;
		}

		return "teamScore";
	}

	private String buildAddKey(String type, String sport, String metric, String period) throws Exception {
		return "&type=" + enc(type)
				+ "&sport=" + enc(sport)
				+ "&metric=" + enc(metric)
				+ "&period=" + enc(period);
	}

	private String enc(String value) throws Exception {
		return URLEncoder.encode(value == null ? "" : value, "UTF-8");
	}

	private String getMetricLabel(String type, String metric) {
		if ("team".equals(type)) {
			if ("winRate".equals(metric)) return "승률";
			if ("goal".equals(metric)) return "총득점";
			if ("avgGoal".equals(metric)) return "평균득점";
			if ("played".equals(metric)) return "경기수";
			return "팀점수";
		}

		if ("assist".equals(metric)) return "어시스트";
		if ("point".equals(metric)) return "득점포인트";
		if ("manner".equals(metric)) return "매너점수";
		if ("mom".equals(metric)) return "MOM";
		return "골";
	}

	private String getSportLabel(String sport) {
		if ("soccer".equals(sport)) return "축구";
		if ("futsal".equals(sport)) return "풋살";
		return "전체 종목";
	}

	private String getPeriodLabel(String period) {
		if ("quarter".equals(period)) return "이번 분기";
		if ("year".equals(period)) return "올해";
		return "전체 기간";
	}
}