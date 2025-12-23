<template>
  <div class="app-container">
    <!-- 页面标题 -->
    <div class="header">
      <h1>📚 我的书单</h1>
    </div>

    <!-- 搜索栏和添加按钮 -->
    <div class="toolbar">
      <div class="search-box">
        <el-input
          v-model="searchTitle"
          placeholder="请输入书名搜索"
          style="width: 300px"
          clearable
          @clear="handleSearch"
        />
        <el-button type="primary" @click="handleSearch">搜索</el-button>
        <el-button @click="handleReset">重置</el-button>
      </div>
      <el-button type="success" @click="handleAdd">+ 添加书籍</el-button>
    </div>

    <!-- 书籍列表表格 -->
    <el-table :data="bookList" border style="width: 100%">
      <el-table-column prop="id" label="ID" width="80" align="center" />
      <el-table-column prop="title" label="书名" width="200" />
      <el-table-column prop="author" label="作者" width="120" />
      <el-table-column prop="category" label="分类" width="100" align="center" />
      <el-table-column prop="price" label="价格" width="100" align="center">
        <template #default="scope">
          ¥{{ scope.row.price }}
        </template>
      </el-table-column>
      <el-table-column prop="status" label="状态" width="100" align="center">
        <template #default="scope">
          <el-tag :type="getStatusType(scope.row.status)">
            {{ getStatusText(scope.row.status) }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column prop="publishDate" label="出版日期" width="120" align="center" />
      <el-table-column prop="notes" label="备注" min-width="150" />
      <el-table-column label="操作" width="150" align="center" fixed="right">
        <template #default="scope">
          <el-button type="primary" size="small" @click="handleEdit(scope.row)">
            编辑
          </el-button>
          <el-button type="danger" size="small" @click="handleDelete(scope.row)">
            删除
          </el-button>
        </template>
      </el-table-column>
    </el-table>

    <!-- 新增/编辑弹窗 -->
    <el-dialog
      v-model="dialogVisible"
      :title="dialogTitle"
      width="500px"
      @close="resetForm"
    >
      <el-form
        ref="formRef"
        :model="bookForm"
        :rules="rules"
        label-width="80px"
      >
        <el-form-item label="书名" prop="title">
          <el-input v-model="bookForm.title" placeholder="请输入书名" />
        </el-form-item>
        <el-form-item label="作者" prop="author">
          <el-input v-model="bookForm.author" placeholder="请输入作者" />
        </el-form-item>
        <el-form-item label="分类" prop="category">
          <el-select v-model="bookForm.category" placeholder="请选择分类" style="width: 100%">
            <el-option label="技术" value="技术" />
            <el-option label="小说" value="小说" />
            <el-option label="教材" value="教材" />
            <el-option label="其他" value="其他" />
          </el-select>
        </el-form-item>
        <el-form-item label="价格" prop="price">
          <el-input v-model="bookForm.price" placeholder="请输入价格" type="number" />
        </el-form-item>
        <el-form-item label="状态" prop="status">
          <el-select v-model="bookForm.status" placeholder="请选择阅读状态" style="width: 100%">
            <el-option label="想读" :value="0" />
            <el-option label="在读" :value="1" />
            <el-option label="已读" :value="2" />
          </el-select>
        </el-form-item>
        <el-form-item label="出版日期">
          <el-date-picker
            v-model="bookForm.publishDate"
            type="date"
            placeholder="请选择出版日期"
            format="YYYY-MM-DD"
            value-format="YYYY-MM-DD"
            style="width: 100%"
          />
        </el-form-item>
        <el-form-item label="备注">
          <el-input
            v-model="bookForm.notes"
            type="textarea"
            :rows="3"
            placeholder="请输入备注"
          />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="dialogVisible = false">取消</el-button>
        <el-button type="primary" @click="submitForm">确定</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { getBookList, addBook, updateBook, deleteBook } from './api/book'

// ==================== 数据定义 ====================

// 书籍列表数据
const bookList = ref([])

// 搜索关键词
const searchTitle = ref('')

// 弹窗控制
const dialogVisible = ref(false)
const dialogTitle = ref('添加书籍')
const isEdit = ref(false)

// 表单引用
const formRef = ref(null)

// 表单数据
const bookForm = ref({
  id: null,
  title: '',
  author: '',
  category: '其他',
  price: '',
  status: 0,
  publishDate: '',
  notes: ''
})

// 表单验证规则
const rules = {
  title: [{ required: true, message: '请输入书名', trigger: 'blur' }],
  author: [{ required: true, message: '请输入作者', trigger: 'blur' }],
  category: [{ required: true, message: '请选择分类', trigger: 'change' }],
  price: [{ required: true, message: '请输入价格', trigger: 'blur' }],
  status: [{ required: true, message: '请选择状态', trigger: 'change' }]
}

// ==================== 方法定义 ====================

// 获取书籍列表
const fetchBookList = async () => {
  try {
    const res = await getBookList(searchTitle.value)
    bookList.value = res.data
  } catch (error) {
    ElMessage.error('获取数据失败')
    console.error(error)
  }
}

// 搜索
const handleSearch = () => {
  fetchBookList()
}

// 重置搜索
const handleReset = () => {
  searchTitle.value = ''
  fetchBookList()
}

// 打开新增弹窗
const handleAdd = () => {
  dialogTitle.value = '添加书籍'
  isEdit.value = false
  dialogVisible.value = true
}

// 打开编辑弹窗
const handleEdit = (row) => {
  dialogTitle.value = '编辑书籍'
  isEdit.value = true
  // 复制数据到表单
  bookForm.value = { ...row }
  dialogVisible.value = true
}

// 删除书籍
const handleDelete = async (row) => {
  try {
    await ElMessageBox.confirm(
      `确定要删除《${row.title}》吗？`,
      '提示',
      {
        confirmButtonText: '确定',
        cancelButtonText: '取消',
        type: 'warning'
      }
    )
    await deleteBook(row.id)
    ElMessage.success('删除成功')
    fetchBookList()
  } catch (error) {
    if (error !== 'cancel') {
      ElMessage.error('删除失败')
      console.error(error)
    }
  }
}

// 提交表单
const submitForm = async () => {
  try {
    // 表单验证
    await formRef.value.validate()
    
    if (isEdit.value) {
      // 编辑
      await updateBook(bookForm.value.id, bookForm.value)
      ElMessage.success('修改成功')
    } else {
      // 新增
      await addBook(bookForm.value)
      ElMessage.success('添加成功')
    }
    
    dialogVisible.value = false
    fetchBookList()
  } catch (error) {
    if (error !== false) {
      ElMessage.error('操作失败')
      console.error(error)
    }
  }
}

// 重置表单
const resetForm = () => {
  bookForm.value = {
    id: null,
    title: '',
    author: '',
    category: '其他',
    price: '',
    status: 0,
    publishDate: '',
    notes: ''
  }
  // 清除验证
  if (formRef.value) {
    formRef.value.resetFields()
  }
}

// 获取状态文字
const getStatusText = (status) => {
  const statusMap = {
    0: '想读',
    1: '在读',
    2: '已读'
  }
  return statusMap[status] || '未知'
}

// 获取状态标签类型
const getStatusType = (status) => {
  const typeMap = {
    0: 'info',
    1: 'warning',
    2: 'success'
  }
  return typeMap[status] || 'info'
}

// ==================== 生命周期 ====================

// 页面加载时获取数据
onMounted(() => {
  fetchBookList()
})
</script>

<style scoped>
.app-container {
  max-width: 1200px;
  margin: 0 auto;
  padding: 20px;
}

.header {
  text-align: center;
  margin-bottom: 20px;
}

.header h1 {
  color: #409eff;
  margin: 0;
}

.toolbar {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 20px;
}

.search-box {
  display: flex;
  gap: 10px;
}
</style>
