import Layout from "../layout";


export default function Index({ courses = [] }) {
    return (
        <Layout title="Courses">
            <div className="mb-4 flex items-center justify-between">
                <h2 className="text-xl font-semibold">Courses</h2>
            </div>

            {courses.length === 0 ? (
                <p className="text-gray-600">No courses yet.</p>
            ) : (
                <ul className="space-y-2">
                    {courses.map((c) => (
                        <li key={c.id} className="rounded bg-white p-3 shadow">
                            <div className="font-medium">{c.name}</div>
                            <div className="text-sm text-gray-500">{c.description}</div>
                            <div className="text-xs text-gray-500 mt-1">{c.lessons_count} lessons</div>
                        </li>
                    ))}
                </ul>
            )}
        </Layout>
    );
}
