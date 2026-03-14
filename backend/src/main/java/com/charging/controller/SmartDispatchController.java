package com.charging.controller;

import com.charging.dto.DispatchResultDTO;
import com.charging.service.SmartDispatchingService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 维修任务智能派单接口
 */
@RestController
@RequestMapping("/api/maintenance/dispatch")
@RequiredArgsConstructor
@CrossOrigin
public class SmartDispatchController {

    private final SmartDispatchingService smartDispatchingService;

    /**
     * 智能派单 - 根据故障等级、时间衰减、GPS距离、员工技能匹配推荐最优员工
     */
    @PostMapping("/smart/{taskId}")
    public List<DispatchResultDTO> smartDispatch(@PathVariable Long taskId) {
        return smartDispatchingService.recommendEmployees(taskId);
    }

    /**
     * 执行派单 - 将任务指派给指定员工
     */
    @PostMapping("/assign")
    public void assignTask(@RequestParam Long taskId, @RequestParam Long employeeId) {
        smartDispatchingService.assignTask(taskId, employeeId);
    }
}
