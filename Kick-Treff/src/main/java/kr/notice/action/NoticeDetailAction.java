package kr.notice.action;

import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.controller.Action;

public class NoticeDetailAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        int noticeNum = parseInt(request.getParameter("notice_num"), 1);

        Map<String, Object> notice = createNotice(
            noticeNum,
            "2026 시즌 정기전 일정 안내",
            "안녕하세요. KICK-TREFF 운영팀입니다.\n\n"
          + "2026 시즌 정기전 일정이 확정되어 안내드립니다.\n\n"
          + "이번 시즌부터 매치 일정, 구장 예약, 심판 배정, 경기 결과 기록이 "
          + "KICK-TREFF 플랫폼 내에서 순차적으로 관리됩니다.\n\n"
          + "주요 안내 사항은 다음과 같습니다.\n\n"
          + "1. 정기전 일정은 매주 월요일 오전에 업데이트됩니다.\n"
          + "2. 확정된 매치는 각 팀 대시보드와 매치 상세 페이지에서 확인할 수 있습니다.\n"
          + "3. 심판이 배정된 경기는 경기 종료 후 공식 결과가 등록됩니다.\n"
          + "4. 결과 등록 후 MOM 및 매너 투표가 진행됩니다.\n\n"
          + "더 나은 경기 운영 환경을 제공하기 위해 노력하겠습니다.\n\n"
          + "감사합니다.\n"
          + "KICK-TREFF 운영팀",
            234,
            new Date()
        );

        Map<String, Object> prevNotice = createNotice(
            noticeNum - 1,
            "매너점수 정책 변경 안내",
            "",
            156,
            new Date(System.currentTimeMillis() - 86400000L)
        );

        Map<String, Object> nextNotice = createNotice(
            noticeNum + 1,
            "서비스 점검 공지",
            "",
            89,
            new Date(System.currentTimeMillis() - 172800000L)
        );

        List<Map<String, Object>> recentNotices = new ArrayList<Map<String, Object>>();
        recentNotices.add(createNotice(1, "2026 시즌 정기전 일정 안내", "", 234, new Date()));
        recentNotices.add(createNotice(2, "매너점수 정책 변경 안내", "", 156, new Date()));
        recentNotices.add(createNotice(3, "서비스 점검 공지", "", 89, new Date()));
        recentNotices.add(createNotice(4, "클럽 생성 및 가입 신청 기능 안내", "", 142, new Date()));
        recentNotices.add(createNotice(5, "심판 경기 기록 기능 안내", "", 67, new Date()));

        request.setAttribute("notice", notice);
        request.setAttribute("noticeViewCount", 234);
        request.setAttribute("prevNotice", prevNotice);
        request.setAttribute("nextNotice", nextNotice);
        request.setAttribute("recentNotices", recentNotices);

        return "common/notice/noticeDetail.jsp";
    }

    private Map<String, Object> createNotice(
            int noticeNum,
            String title,
            String content,
            int viewCount,
            Date createdAt) {

        Map<String, Object> notice = new HashMap<String, Object>();

        notice.put("noticeNum", noticeNum);
        notice.put("title", title);
        notice.put("content", content);
        notice.put("viewCount", viewCount);
        notice.put("createdAt", createdAt);
        notice.put("updatedAt", null);

        return notice;
    }

    private int parseInt(String value, int defaultValue) {
        try {
            if (value == null || value.trim().length() == 0) {
                return defaultValue;
            }

            return Integer.parseInt(value.trim());

        } catch (NumberFormatException e) {
            return defaultValue;
        }
    }
}