package com.campus.life.ai;

import com.campus.life.common.UserType;
import com.campus.life.common.PageResult;
import com.campus.life.dto.ActivityVO;
import com.campus.life.dto.BookQueryRequest;
import com.campus.life.dto.BookVO;
import com.campus.life.dto.MonthlySummaryVO;
import com.campus.life.dto.SeatQueryRequest;
import com.campus.life.entity.Book;
import com.campus.life.entity.CampusCard;
import com.campus.life.entity.Course;
import com.campus.life.entity.LibrarySeat;
import com.campus.life.entity.LostFound;
import com.campus.life.service.ActivityService;
import com.campus.life.service.BookService;
import com.campus.life.service.CampusCardService;
import com.campus.life.service.CourseService;
import com.campus.life.service.LostFoundService;
import com.campus.life.service.MessageService;
import com.campus.life.service.SeatService;
import com.campus.life.utils.UserContext;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ArrayNode;
import com.fasterxml.jackson.databind.node.ObjectNode;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Component;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.time.temporal.ChronoUnit;
import java.util.List;
import java.util.Map;

/**
 * AI 工具注册表（Function Calling）
 * <p>
 * 注册一批【只读】查询工具供大模型调用，全部面向「当前登录用户自己的数据」或公开数据：
 * - 课程：走 CourseService，内部按 userType 在 student_course / teacher_course 双表派发
 * - 校园卡：走 CampusCardService，同样双表派发
 * - 失物招领 / 活动 / 图书 / 座位：公开或平台数据
 * <p>
 * ⚠️ 只允许查询，禁止注册任何写操作工具（充值/报名/预约等），避免模型误触发行副作用。
 */
@Slf4j
@Component
@RequiredArgsConstructor
public class AiToolRegistry {

    private final ObjectMapper objectMapper = new ObjectMapper();
    private static final DateTimeFormatter DATETIME_FMT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm");

    private final CourseService courseService;
    private final CampusCardService campusCardService;
    private final LostFoundService lostFoundService;
    private final ActivityService activityService;
    private final BookService bookService;
    private final SeatService seatService;
    private final MessageService messageService;

    /**
     * 构建传给大模型的工具定义数组（JSON Schema）
     */
    public ArrayNode buildToolDefinitions() {
        ArrayNode tools = objectMapper.createArrayNode();
        tools.add(function("query_today_courses", "查询当前登录用户「今天」的课程安排（自动按当前周次过滤）",
                objectMapper.createObjectNode()));
        tools.add(function("query_week_courses", "查询当前登录用户某一周的完整课表",
                schema(Map.of(
                        "week", Map.of("type", "integer", "description", "周次，1-20。用户未指明周次时不要传")))));
        tools.add(function("query_card_summary", "查询当前登录用户的校园卡余额、卡状态与最近几个月的充值/消费汇总",
                objectMapper.createObjectNode()));
        tools.add(function("search_lost_found", "按关键词/分类/类型搜索校园失物招领信息",
                schema(Map.of(
                        "keyword", Map.of("type", "string", "description", "关键词，匹配标题与地点，如「钥匙」「校园卡」"),
                        "category", Map.of("type", "string", "description", "分类：证件/电子产品/钥匙/书籍/其他，可为空"),
                        "type", Map.of("type", "string", "enum", List.of("lost", "found"), "description", "lost=寻物启事，found=失物招领，可为空表示全部")))));
        tools.add(function("list_activities", "查询当前正在报名中的校园活动（含时间、地点、报名人数）",
                objectMapper.createObjectNode()));
        tools.add(function("search_books", "按书名/作者/ISBN检索图书馆藏书及可借册数",
                schema(Map.of(
                        "keyword", Map.of("type", "string", "description", "检索关键词")))));
        tools.add(function("query_free_seats", "查询图书馆某楼层的空余座位",
                schema(Map.of(
                        "floor", Map.of("type", "integer", "description", "楼层，例如 1/2/3。用户未说明楼层时先追问"),
                        "date", Map.of("type", "string", "description", "日期，格式 yyyy-MM-dd，缺省为今天")))));
        tools.add(function("count_unread_messages", "查询当前登录用户的站内未读消息数量",
                objectMapper.createObjectNode()));
        return tools;
    }

    /**
     * 执行一次工具调用，返回 JSON 字符串结果（作为 tool 消息回传给模型）
     */
    public String invoke(String name, JsonNode args) {
        log.debug("AI tool invoke: name={}, args={}", name, args);
        return switch (name) {
            case "query_today_courses" -> queryTodayCourses();
            case "query_week_courses" -> queryWeekCourses(args);
            case "query_card_summary" -> queryCardSummary();
            case "search_lost_found" -> searchLostFound(args);
            case "list_activities" -> listActivities();
            case "search_books" -> searchBooks(args);
            case "query_free_seats" -> queryFreeSeats(args);
            case "count_unread_messages" -> countUnreadMessages();
            default -> errorResult("未知工具: " + name);
        };
    }

    // ==================== 工具实现 ====================

    /**
     * 今天是否有课：按前端 DateUtil 同款口径计算当前星期几与周次
     */
    private String queryTodayCourses() {
        LocalDate today = LocalDate.now();
        int dayOfWeek = today.getDayOfWeek().getValue(); // 1=周一 ... 7=周日
        int week = currentWeek();
        List<Course> courses = courseService.listCoursesByDay(dayOfWeek, week);
        ObjectNode result = objectMapper.createObjectNode();
        result.put("date", today.toString());
        result.put("dayOfWeek", dayOfWeek);
        result.put("week", week);
        result.set("courses", courseArray(courses));
        return result.toString();
    }

    private String queryWeekCourses(JsonNode args) {
        int week = args.path("week").asInt(0);
        if (week < 1 || week > 20) {
            week = currentWeek();
        }
        List<Course> courses = courseService.listCoursesByWeek(week);
        ObjectNode result = objectMapper.createObjectNode();
        result.put("week", week);
        result.set("courses", courseArray(courses));
        return result.toString();
    }

    private String queryCardSummary() {
        CampusCard card = campusCardService.getCurrentCard();
        List<MonthlySummaryVO> monthly = campusCardService.getMonthlySummary();
        ObjectNode result = objectMapper.createObjectNode();
        result.put("cardNo", card.getCardNo());
        result.put("balance", card.getBalance() == null ? null : card.getBalance().toPlainString());
        result.put("userName", card.getUserName());
        result.put("status", card.getStatus());
        ArrayNode monthlyArr = result.putArray("monthlySummary");
        for (MonthlySummaryVO m : monthly) {
            ObjectNode node = monthlyArr.addObject();
            node.put("month", m.getMonth());
            node.put("totalRecharge", m.getTotalRecharge() == null ? "0" : m.getTotalRecharge().toPlainString());
            node.put("totalConsume", m.getTotalConsume() == null ? "0" : m.getTotalConsume().toPlainString());
        }
        return result.toString();
    }

    private String searchLostFound(JsonNode args) {
        String keyword = args.path("keyword").asText(null);
        String category = args.path("category").asText(null);
        String type = args.path("type").asText(null);
        List<LostFound> list = lostFoundService
                .pageList(1L, 8L, type, category, keyword)
                .getRecords();
        ArrayNode arr = objectMapper.createArrayNode();
        for (LostFound item : list) {
            ObjectNode node = arr.addObject();
            node.put("id", item.getId());
            node.put("type", item.getType());
            node.put("title", item.getTitle());
            node.put("category", item.getCategory());
            node.put("location", item.getLocation());
            node.put("status", item.getStatus());
            node.put("eventTime", item.getEventTime() == null ? null : item.getEventTime().format(DATETIME_FMT));
            node.put("contact", item.getContact());
        }
        return wrapList("items", arr).toString();
    }

    private String listActivities() {
        List<ActivityVO> activities = activityService.getActivityList("registration");
        ArrayNode arr = objectMapper.createArrayNode();
        for (ActivityVO a : activities) {
            ObjectNode node = arr.addObject();
            node.put("id", a.getId());
            node.put("title", a.getTitle());
            node.put("location", a.getLocation());
            node.put("startTime", a.getStartTime() == null ? null : a.getStartTime().format(DATETIME_FMT));
            node.put("endTime", a.getEndTime() == null ? null : a.getEndTime().format(DATETIME_FMT));
            node.put("registered", a.getCurrentParticipants() == null ? 0 : a.getCurrentParticipants());
            node.put("maxParticipants", a.getMaxParticipants());
        }
        return wrapList("activities", arr).toString();
    }

    private String searchBooks(JsonNode args) {
        BookQueryRequest request = new BookQueryRequest();
        request.setKeyword(args.path("keyword").asText(null));
        request.setPage(1);
        request.setSize(8);
        PageResult<BookVO> page = bookService.searchBooks(request);
        ArrayNode arr = objectMapper.createArrayNode();
        for (BookVO b : page.getRecords()) {
            ObjectNode node = arr.addObject();
            node.put("name", b.getName());
            node.put("author", b.getAuthor());
            node.put("publisher", b.getPublisher());
            node.put("category", b.getCategory());
            node.put("location", b.getLocation());
            node.put("availableCopies", b.getAvailableCopies());
            node.put("totalCopies", b.getTotalCopies());
        }
        ObjectNode result = wrapList("books", arr);
        result.put("total", page.getTotal());
        return result.toString();
    }

    private String queryFreeSeats(JsonNode args) {
        JsonNode floorNode = args.path("floor");
        if (!floorNode.isInt()) {
            return errorResult("缺少楼层参数，请先询问用户要到几楼自习");
        }
        SeatQueryRequest request = new SeatQueryRequest();
        request.setFloor(floorNode.asInt());
        String dateStr = args.path("date").asText(null);
        request.setDate(dateStr == null || dateStr.isBlank() ? LocalDate.now() : LocalDate.parse(dateStr));
        List<LibrarySeat> seats = seatService.querySeats(request);
        long freeCount = seats.stream().filter(s -> "available".equals(s.getStatus())).count();
        ObjectNode result = objectMapper.createObjectNode();
        result.put("floor", request.getFloor());
        result.put("date", request.getDate().toString());
        result.put("totalCount", seats.size());
        result.put("freeCount", freeCount);
        ArrayNode arr = result.putArray("freeSeats");
        seats.stream()
                .filter(s -> "available".equals(s.getStatus()))
                .limit(10)
                .forEach(s -> {
                    ObjectNode node = arr.addObject();
                    node.put("seatNo", s.getSeatNo());
                    node.put("area", s.getArea());
                });
        return result.toString();
    }

    private String countUnreadMessages() {
        Long userId = UserContext.getUserId();
        List<com.campus.life.dto.MessageVO> messages = messageService.getMyMessages(userId, null);
        long unread = messages.stream().filter(m -> Boolean.FALSE.equals(m.getIsRead())).count();
        ObjectNode result = objectMapper.createObjectNode();
        result.put("unreadCount", unread);
        result.put("totalCount", messages.size());
        return result.toString();
    }

    // ==================== 辅助方法 ====================

    /**
     * 课程列表压缩输出（学生课表含 teacher/credit，教师课表含 className）
     */
    private ArrayNode courseArray(List<Course> courses) {
        ArrayNode arr = objectMapper.createArrayNode();
        boolean isTeacher = UserContext.getUserTypeEnum() == UserType.TEACHER;
        for (Course c : courses) {
            ObjectNode node = arr.addObject();
            node.put("name", c.getName());
            node.put("classroom", c.getClassroom());
            node.put("dayOfWeek", c.getDayOfWeek());
            node.put("startSection", c.getStartSection());
            node.put("endSection", c.getEndSection());
            node.put("weekStart", c.getWeekStart());
            node.put("weekEnd", c.getWeekEnd());
            if (isTeacher) {
                node.put("className", field(c, "className"));
            } else {
                node.put("teacher", field(c, "teacher"));
            }
        }
        return arr;
    }

    /**
     * 读取子类特有字段（teacher / className），避免向下转型依赖具体实体
     */
    private String field(Course course, String fieldName) {
        try {
            Object value = course.getClass().getMethod("get" + fieldName.substring(0, 1).toUpperCase() + fieldName.substring(1)).invoke(course);
            return value == null ? null : value.toString();
        } catch (Exception e) {
            return null;
        }
    }

    /**
     * 当前周次：与前端 DateUtil 口径完全一致
     * （春季学期 3 月 1 日开学 / 秋季学期 9 月 1 日开学，1 月视为上一年秋季学期延续，周次限 1-20）
     */
    private int currentWeek() {
        LocalDate today = LocalDate.now();
        int month = today.getMonthValue();
        LocalDate semesterStart;
        if (month >= 2 && month <= 7) {
            semesterStart = LocalDate.of(today.getYear(), 3, 1);
        } else if (month >= 8) {
            semesterStart = LocalDate.of(today.getYear(), 9, 1);
        } else {
            semesterStart = LocalDate.of(today.getYear() - 1, 9, 1);
        }
        long diffDays = ChronoUnit.DAYS.between(semesterStart, today);
        if (diffDays < 0) {
            return 1;
        }
        int week = (int) (diffDays / 7) + 1;
        return Math.min(Math.max(week, 1), 20);
    }

    private ObjectNode wrapList(String fieldName, ArrayNode arr) {
        ObjectNode result = objectMapper.createObjectNode();
        result.set(fieldName, arr);
        result.put("count", arr.size());
        return result;
    }

    private String errorResult(String message) {
        ObjectNode node = objectMapper.createObjectNode();
        node.put("error", message);
        return node.toString();
    }

    private ObjectNode function(String name, String description, ObjectNode parameters) {
        ObjectNode tool = objectMapper.createObjectNode();
        tool.put("type", "function");
        ObjectNode fn = tool.putObject("function");
        fn.put("name", name);
        fn.put("description", description);
        fn.set("parameters", parameters);
        return tool;
    }

    private ObjectNode schema(Map<String, Map<String, Object>> props) {
        ObjectNode parameters = objectMapper.createObjectNode();
        parameters.put("type", "object");
        ObjectNode properties = parameters.putObject("properties");
        for (Map.Entry<String, Map<String, Object>> entry : props.entrySet()) {
            ObjectNode prop = properties.putObject(entry.getKey());
            for (Map.Entry<String, Object> attr : entry.getValue().entrySet()) {
                Object value = attr.getValue();
                if (value instanceof List<?> list) {
                    ArrayNode arr = prop.putArray(attr.getKey());
                    list.forEach(item -> arr.add(item.toString()));
                } else {
                    prop.put(attr.getKey(), value.toString());
                }
            }
        }
        return parameters;
    }
}
