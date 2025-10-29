export default function Layout({ children, title = 'Study Manager' }) {
    return (
        <div className="min-h-screen bg-gray-100 text-gray-900">
            <header className="bg-white p-4 shadow">
                <div className="mx-auto flex max-w-5xl items-center justify-between">
                    <h1 className="font-bold">{title}</h1>
                    <nav className="space-x-4">
                        <a href="/" className="text-blue-600">
                            Courses
                        </a>
                        <a href="/about" className="text-blue-600">
                            About
                        </a>
                    </nav>
                </div>
            </header>
            <main className="mx-auto max-w-5xl p-6">{children}</main>
        </div>
    );
}
