package com.charging.service;

import com.charging.dto.EmployeeDTO;
import com.charging.entity.Employee;
import com.charging.mapper.EmployeeMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.concurrent.TimeUnit;
import java.util.stream.Collectors;

/**
 * 员工服务 - 支持 Redis 缓存人员位置数据
 */
@Service
@RequiredArgsConstructor
public class EmployeeService {

    private final EmployeeMapper employeeMapper;
    private final RedisTemplate<String, Object> redisTemplate;

    private static final String EMPLOYEE_LOCATION_CACHE_KEY = "charging:employee:locations";
    private static final long CACHE_EXPIRE_MINUTES = 10;

    /**
     * 获取员工列表（带位置缓存）
     */
    @SuppressWarnings("unchecked")
    public List<EmployeeDTO> getEmployeesWithLocation() {
        List<EmployeeDTO> cached = (List<EmployeeDTO>) redisTemplate.opsForValue().get(EMPLOYEE_LOCATION_CACHE_KEY);
        if (cached != null) {
            return cached;
        }
        List<Employee> employees = employeeMapper.selectAll();
        List<EmployeeDTO> result = employees.stream()
                .map(this::toDTO)
                .collect(Collectors.toList());
        redisTemplate.opsForValue().set(EMPLOYEE_LOCATION_CACHE_KEY, result, CACHE_EXPIRE_MINUTES, TimeUnit.MINUTES);
        return result;
    }

    /**
     * 更新员工位置并刷新缓存
     */
    public void updateEmployeeLocation(Long employeeId, Double latitude, Double longitude) {
        Employee employee = employeeMapper.selectById(employeeId);
        if (employee != null) {
            employee.setLatitude(latitude);
            employee.setLongitude(longitude);
            employeeMapper.updateLocation(employee);
            redisTemplate.delete(EMPLOYEE_LOCATION_CACHE_KEY);
        }
    }

    public List<Employee> getAllEmployees() {
        return employeeMapper.selectAll();
    }

    private EmployeeDTO toDTO(Employee e) {
        EmployeeDTO dto = new EmployeeDTO();
        dto.setId(e.getId());
        dto.setName(e.getName());
        dto.setSkills(e.getSkills());
        dto.setLatitude(e.getLatitude());
        dto.setLongitude(e.getLongitude());
        return dto;
    }
}
