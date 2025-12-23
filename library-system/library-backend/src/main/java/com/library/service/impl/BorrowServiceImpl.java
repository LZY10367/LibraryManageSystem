package com.library.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.library.dto.BorrowQueryDTO;
import com.library.entity.Book;
import com.library.entity.BorrowRecord;
import com.library.entity.User;
import com.library.exception.BusinessException;
import com.library.mapper.BookMapper;
import com.library.mapper.BorrowRecordMapper;
import com.library.mapper.UserMapper;
import com.library.service.BorrowService;
import com.library.vo.BorrowRecordVO;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.time.LocalDateTime;

@Service
public class BorrowServiceImpl extends ServiceImpl<BorrowRecordMapper, BorrowRecord> implements BorrowService {
    
    @Autowired
    private BookMapper bookMapper;
    
    @Autowired
    private UserMapper userMapper;
    
    //TODO 实现借阅申请业务逻辑

    
    @Override
    public void applyReturn(Long userId, Long id) {
        // 1. 记录存在校验：借阅记录存在
        BorrowRecord record = this.getById(id);
        if (record == null) {
            throw new BusinessException("借阅记录不存在");
        }
        
        // 2. 用户归属校验：记录属于当前登录用户
        if (!record.getUserId().equals(userId)) {
            throw new BusinessException("无权操作此借阅记录");
        }
        
        // 3. 记录状态校验：status = 'borrowing' 或 'overdue'
        if (!"borrowing".equals(record.getStatus()) && !"overdue".equals(record.getStatus())) {
            throw new BusinessException("当前状态无法申请还书");
        }
        
        record.setStatus("returning");
        this.updateById(record);
    }
    
    @Override
    public void renewBorrow(Long userId, Long id) {
        // 1. 记录存在校验：借阅记录存在
        BorrowRecord record = this.getById(id);
        if (record == null) {
            throw new BusinessException("借阅记录不存在");
        }
        
        // 2. 用户归属校验：记录属于当前登录用户
        if (!record.getUserId().equals(userId)) {
            throw new BusinessException("无权操作此借阅记录");
        }
        
        // 3. 记录状态校验：status = 'borrowing'
        if (!"borrowing".equals(record.getStatus())) {
            throw new BusinessException("当前状态无法续借");
        }
        
        // 4. 续借次数校验：renew_count < 1
        if (record.getRenewCount() >= 1) {
            throw new BusinessException("已达到最大续借次数");
        }
        
        // 5. 逾期校验：due_time > 当前时间
        if (record.getDueTime() != null && record.getDueTime().isBefore(LocalDateTime.now())) {
            throw new BusinessException("已逾期，无法续借");
        }
        
        // 续借延长30天
        record.setDueTime(record.getDueTime().plusDays(30));
        record.setRenewCount(record.getRenewCount() + 1);
        
        this.updateById(record);
    }
    
    @Override
    public IPage<BorrowRecordVO> getMyBorrowList(Long userId, BorrowQueryDTO queryDTO) {
        Page<BorrowRecord> page = new Page<>(queryDTO.getPageNum(), queryDTO.getPageSize());
        
        LambdaQueryWrapper<BorrowRecord> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(BorrowRecord::getUserId, userId);
        
        // 状态筛选
        if (StringUtils.hasText(queryDTO.getStatus())) {
            wrapper.eq(BorrowRecord::getStatus, queryDTO.getStatus());
        }
        
        wrapper.orderByDesc(BorrowRecord::getCreateTime);
        
        IPage<BorrowRecord> recordPage = this.page(page, wrapper);
        
        // 转换为VO并填充图书信息
        return recordPage.convert(this::convertToVO);
    }
    
    @Override
    public IPage<BorrowRecordVO> getAllBorrowList(BorrowQueryDTO queryDTO) {
        Page<BorrowRecord> page = new Page<>(queryDTO.getPageNum(), queryDTO.getPageSize());
        
        LambdaQueryWrapper<BorrowRecord> wrapper = new LambdaQueryWrapper<>();
        
        // 状态筛选
        if (StringUtils.hasText(queryDTO.getStatus())) {
            wrapper.eq(BorrowRecord::getStatus, queryDTO.getStatus());
        }
        
        // 关键字搜索（书名或借阅人）- 需要关联查询，这里简化处理
        // 如果需要精确搜索，可以使用XML映射
        
        wrapper.orderByDesc(BorrowRecord::getCreateTime);
        
        IPage<BorrowRecord> recordPage = this.page(page, wrapper);
        
        // 转换为VO并填充用户和图书信息
        return recordPage.convert(this::convertToVO);
    }
    
    //TODO 编写审核通过业务逻辑

    //TODO 编写审核拒绝业务逻辑
    
    @Override
    @Transactional
    public void confirmReturn(Long id) {
        // 1. 记录存在校验：借阅记录存在
        BorrowRecord record = this.getById(id);
        if (record == null) {
            throw new BusinessException("借阅记录不存在");
        }
        
        // 2. 记录状态校验：status = 'returning'
        if (!"returning".equals(record.getStatus())) {
            throw new BusinessException("该记录不是还书中状态，无法确认");
        }
        
        // 设置归还时间
        record.setStatus("returned");
        record.setReturnTime(LocalDateTime.now());
        
        this.updateById(record);
        
        // 图书库存+1
        Book book = bookMapper.selectById(record.getBookId());
        if (book != null) {
            book.setStock(book.getStock() + 1);
            bookMapper.updateById(book);
        }
    }
    
    /**
     * 转换为VO并填充关联信息
     */
    private BorrowRecordVO convertToVO(BorrowRecord record) {
        BorrowRecordVO vo = new BorrowRecordVO();
        BeanUtils.copyProperties(record, vo);
        
        // 填充用户信息
        User user = userMapper.selectById(record.getUserId());
        if (user != null) {
            vo.setUsername(user.getUsername());
            vo.setRealName(user.getRealName());
        }
        
        // 填充图书信息
        Book book = bookMapper.selectById(record.getBookId());
        if (book != null) {
            vo.setBookName(book.getBookName());
            vo.setCoverImg(book.getCoverImg());
            vo.setAuthor(book.getAuthor());
        }
        
        return vo;
    }
}
