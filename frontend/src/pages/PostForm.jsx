import { useEffect, useState } from 'react'
import { useNavigate, useParams } from 'react-router-dom'
import toast from 'react-hot-toast'

import api from '../api/axios'
import Sidebar from '../components/Sidebar'

export default function PostForm() {
  const [title, setTitle] = useState('')
  const [content, setContent] = useState('')
  const [fetchLoading, setFetchLoading] = useState(false)
  const [saving, setSaving] = useState(false)

  const { id } = useParams()
  const navigate = useNavigate()
  const isEditing = Boolean(id)

  // Load existing post data when editing
  useEffect(() => {
    if (!isEditing) return

    setFetchLoading(true)
    api
      .get('/posts')
      .then((res) => {
        const post = res.data.find((p) => p.id === parseInt(id))
        if (post) {
          setTitle(post.title)
          setContent(post.content)
        } else {
          toast.error('Post not found')
          navigate('/posts')
        }
      })
      .catch(() => {
        toast.error('Failed to load post')
        navigate('/posts')
      })
      .finally(() => setFetchLoading(false))
  }, [id, isEditing, navigate])

  const handleSubmit = async (e) => {
    e.preventDefault()
    if (!title.trim() || !content.trim()) {
      toast.error('Title and content are required')
      return
    }

    setSaving(true)
    try {
      if (isEditing) {
        await api.put(`/posts/${id}`, { title, content })
        toast.success('Post updated successfully!')
      } else {
        await api.post('/posts', { title, content })
        toast.success('Post created successfully!')
      }
      navigate('/posts')
    } catch (error) {
      toast.error(error.response?.data?.detail || 'Failed to save post')
    } finally {
      setSaving(false)
    }
  }

  if (fetchLoading) {
    return (
      <div className="flex min-h-screen bg-gray-100">
        <Sidebar />
        <main className="flex-1 flex items-center justify-center">
          <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-blue-600"></div>
        </main>
      </div>
    )
  }

  return (
    <div className="flex min-h-screen bg-gray-100">
      <Sidebar />

      <main className="flex-1 p-8">
        <h1 className="text-3xl font-bold text-gray-800 mb-8">
          {isEditing ? 'Edit Post' : 'Create New Post'}
        </h1>

        <form
          onSubmit={handleSubmit}
          className="bg-white rounded-xl shadow p-8 space-y-6 max-w-2xl"
        >
          <div>
            <label className="block text-sm font-medium text-gray-700 mb-2">
              Title
            </label>
            <input
              type="text"
              value={title}
              onChange={(e) => setTitle(e.target.value)}
              placeholder="Enter post title"
              className="w-full px-4 py-3 border border-gray-300 rounded-xl focus:outline-none focus:ring-2 focus:ring-blue-500 transition"
            />
          </div>

          <div>
            <label className="block text-sm font-medium text-gray-700 mb-2">
              Content
            </label>
            <textarea
              value={content}
              onChange={(e) => setContent(e.target.value)}
              placeholder="Write your post content here…"
              rows={10}
              className="w-full px-4 py-3 border border-gray-300 rounded-xl focus:outline-none focus:ring-2 focus:ring-blue-500 transition resize-y"
            />
          </div>

          <div className="flex gap-3">
            <button
              type="submit"
              disabled={saving}
              className="bg-blue-600 hover:bg-blue-700 text-white px-6 py-3 rounded-xl font-medium transition-colors disabled:opacity-50 disabled:cursor-not-allowed"
            >
              {saving ? 'Saving…' : isEditing ? 'Update Post' : 'Create Post'}
            </button>
            <button
              type="button"
              onClick={() => navigate('/posts')}
              className="bg-gray-200 hover:bg-gray-300 text-gray-700 px-6 py-3 rounded-xl font-medium transition-colors"
            >
              Cancel
            </button>
          </div>
        </form>
      </main>
    </div>
  )
}
